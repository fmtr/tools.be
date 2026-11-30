import path
import string
import introspect
import global
import math
import json
import tools
import tools_logger

var logger = tools_logger.logger

class Spy
    var calls
    var responses

    def init()
        self.calls = []
        self.responses = {}
    end

    def stub(method_name, result)
        self.responses[method_name] = result
        return self
    end

    def member(name)
        var spy = self
        return def(*args)
            var recorded_args = []
            var index = 1
            while index < size(args)
                recorded_args.push(args[index])
                index += 1
            end
            spy.calls.push({"name": name, "args": recorded_args})
            return spy.responses.find(name)
        end
    end

    def callback(name)
        var spy = self
        return def(*args)
            spy.calls.push({"name": name, "args": args})
            return spy.responses.find(name)
        end
    end

    def _same_args(actual, expected)
        if size(actual) != size(expected)
            return false
        end
        var index = 0
        while index < size(actual)
            if actual[index] != expected[index]
                return false
            end
            index += 1
        end
        return true
    end

    def count(method_name)
        #- Count invocations regardless of the argument values or order. -#
        var total = 0
        for entry: self.calls
            if entry['name'] == method_name
                total += 1
            end
        end
        return total
    end

    def assert_called(method_name, expected_args, expected_count)
        var count = 0
        for call: self.calls
            if call["name"] == method_name
                assert(self._same_args(call["args"], expected_args), f"Unexpected arguments for {method_name}")
                count += 1
            end
        end
        assert(count == expected_count, f"Expected {expected_count} calls to {method_name}, got {count}")
        return true
    end

    def reset()
        self.calls = []
        return self
    end

    def tostring()
        return "Spy"
    end
end

def assert_true(actual, message)
    assert(actual == true, f"{message}: expected true, got {actual}")
    return true
end

def assert_false(actual, message)
    assert(actual == false, f"{message}: expected false, got {actual}")
    return true
end

def assert_equal(actual, expected, message)
    assert(actual == expected, f"{message}: expected {expected}, got {actual}")
    return true
end

def assert_near(actual, expected, tolerance, message)
    assert(math.abs(actual - expected) <= tolerance, f"{message}: expected {expected} ± {tolerance}, got {actual}")
    return true
end

def assert_not_nil(actual, message)
    assert(actual != nil, f"{message}: expected a value")
    return true
end

def assert_raises(expected_error, callback, *expected_messages)
    var did_raise = false
    try
        callback()
    except .. as error, message
        did_raise = true
        assert(str(error) == expected_error, f"Unexpected exception type: expected {expected_error}, got {error}")
        if size(expected_messages) > 0
            assert(str(message) == expected_messages[0], f"{expected_messages[0]}: got {message}")
        end
    end
    assert(did_raise, "Expected callback to raise")
    return true
end

def with_stub(target, member_name, replacement, callback)
    import introspect

    var original = introspect.get(target, member_name)
    introspect.set(target, member_name, replacement)
    var result
    try
        result = callback()
    except .. as error, message
        introspect.set(target, member_name, original)
        raise error, message
    end
    introspect.set(target, member_name, original)
    return result
end

def _make_parameterized_test(callback, values)
    return def()
        call(callback, values)
    end
end

def parameterize(base_name, cases, callback)
    var generated_names = []
    for test_case: cases
        var test_name = base_name .. "_" .. test_case["name"]
        global.setmember(test_name, _make_parameterized_test(callback, test_case["values"]))
        generated_names.push(test_name)
    end
    return generated_names
end

var RUNNER_CASE_DELAY_MS = 1

class Runner
    var prefix
    var modules
    var run_id
    var log_path
    var state
    var remaining
    var results
    var registry
    var current_timer
    var current_module
    var current_suite
    var current_cases
    var case_index
    var module_started_at
    var module_heap_before_bytes
    var module_result

    static def _log_path(prefix, run_id)
        return "/testing_" .. prefix .. "_" .. run_id .. ".json"
    end

    static def _uuid_crc_id(uuid_value)
        import crc
        var uuid_bytes = bytes().fromstring(uuid_value)
        return f'{crc.crc32(0, uuid_bytes):08x}'
    end

    static def _new_run_id(prefix)
        #- A fresh VM may repeat the UUID sequence. Never resume an unrelated run. -#
        import uuid
        var id = Runner._uuid_crc_id(uuid.uuid4())
        while path.exists(Runner._log_path(prefix, id))
            id = Runner._uuid_crc_id(uuid.uuid4())
        end
        return id
    end

    static def run(prefix, modules, run_id)
        var runner = Runner(prefix, modules, run_id)
        runner.start()
        return runner.run_id
    end

    def init(prefix, modules, run_id)
        self.prefix = prefix
        self.modules = modules
        self.run_id = run_id == nil ? Runner._new_run_id(prefix) : run_id
        self.log_path = Runner._log_path(prefix, self.run_id)
        self.state = nil
        self.remaining = []
        self.results = {}
        self.registry = tools.callbacks.Registry()
        self.current_timer = nil
        self.current_module = nil
        self.current_suite = nil
        self.current_cases = []
        self.case_index = 0
        self.module_started_at = nil
        self.module_heap_before_bytes = nil
        self.module_result = nil
    end

    def _selected_module(filename)
        if !string.startswith(filename, self.prefix .. "_test_") || !string.endswith(filename, ".be")
            return nil
        end
        var module_name = string.split(filename, ".")[0]
        if self.modules != nil && self.modules.find(module_name) == nil
            return nil
        end
        return module_name
    end

    def _filter_modules(filenames)
        var gathered = []
        for filename: filenames
            if self._selected_module(filename) != nil
                gathered.push(filename)
            end
        end
        return gathered
    end

    def _gather_modules()
        return self._filter_modules(path.listdir("/"))
    end

    def _snapshot()
        return {
            "run_id": self.run_id,
            "prefix": self.prefix,
            "remaining": self.remaining,
            "results": self.results,
        }
    end

    def _initialize_state()
        self.remaining = self._gather_modules()
        self.results = {}
        self.state = self._snapshot()
        return self.state
    end

    def _write_snapshot_attempt(temp_path, snapshot_json, expected_size, expected_crc, attempt)
        var stage = "open"
        var written_bytes = 0
        var file = nil
        var memory = tasmota.memory()
        logger.info(f"TESTING snapshot attempt={attempt}/4 path={temp_path} bytes={expected_size} crc32={expected_crc} heap_free_bytes={tasmota.get_free_heap()} memory={memory}")

        try
            file = open(temp_path, "w")
            stage = "write"
            file.write(snapshot_json)
            written_bytes = file.size()
            stage = "flush"
            file.flush()
            file.close()
            file = nil

            stage = "verify_open"
            file = open(temp_path, "r")
            stage = "verify"
            written_bytes = file.size()
            assert(written_bytes == expected_size, "snapshot read-back size did not match payload")
            var offset = 0
            while offset < expected_size
                var chunk_end = offset + 255
                if chunk_end >= expected_size
                    chunk_end = expected_size - 1
                end
                var actual_chunk = file.read(chunk_end - offset + 1)
                assert(actual_chunk == snapshot_json[offset..chunk_end], "snapshot read-back content did not match payload")
                offset = chunk_end + 1
            end
            file.close()
            file = nil
            return written_bytes
        except .. as error, message
            if file != nil
                written_bytes = file.size()
                file.close()
                file = nil
            end
            memory = tasmota.memory()
            logger.info(f"TESTING snapshot attempt={attempt}/4 failed stage={stage} bytes={expected_size} written={written_bytes} crc32={expected_crc} heap_free_bytes={tasmota.get_free_heap()} memory={memory}: {error} {message}")
            raise error, message
        end
    end

    static def _retry_snapshot_attempts(write_attempt)
        var retry_delays = [2, 4, 8]
        var attempt = 1
        var last_error = nil
        var last_message = nil

        while attempt <= 4
            try
                write_attempt(attempt)
                return attempt
            except .. as error, message
                last_error = error
                last_message = message
                logger.info(f"TESTING snapshot retry attempt={attempt}/4 failed: {error} {message}")
                if attempt <= size(retry_delays)
                    logger.info(f"TESTING snapshot retry attempt={attempt + 1}/4 delay_ms={retry_delays[attempt - 1]}")
                    tasmota.delay(retry_delays[attempt - 1])
                end
                attempt += 1
            end
        end

        raise last_error, last_message
    end

    def _write_snapshot()
        import crc

        self.state = self._snapshot()
        var snapshot_json = json.dump(self.state) .. "\n"
        var snapshot_bytes = bytes().fromstring(snapshot_json)
        var expected_size = size(snapshot_json)
        var expected_crc = f'{crc.crc32(0, snapshot_bytes):08x}'
        snapshot_bytes = nil
        tasmota.gc()
        var temp_path = self.log_path .. ".tmp"
        var write_attempt = def(attempt)
            return self._write_snapshot_attempt(temp_path, snapshot_json, expected_size, expected_crc, attempt)
        end
        var attempt_count = 0

        try
            attempt_count = Runner._retry_snapshot_attempts(write_attempt)
        except .. as error, message
            path.remove(temp_path)
            var free_kb = tasmota.cmd("UfsFree").find("UfsFree")
            logger.info(f"TESTING snapshot write exhausted attempts=4 path={temp_path} bytes={expected_size} crc32={expected_crc} free_kb={free_kb}: {error} {message}")
            var offset = 0
            while offset < expected_size
                var chunk_end = offset + 159
                if chunk_end >= expected_size
                    chunk_end = expected_size - 1
                end
                var payload_chunk = snapshot_json[offset..chunk_end]
                logger.info(f"TESTING snapshot payload offset={offset} text={payload_chunk}")
                offset = chunk_end + 1
            end
            raise error, message
        end

        assert(path.rename(temp_path, self.log_path), "could not replace snapshot with verified temporary file")
        logger.info(f"TESTING snapshot committed path={self.log_path} bytes={expected_size} crc32={expected_crc} attempts={attempt_count}")
    end

    def _read_snapshot()
        var file = open(self.log_path, "r")
        var snapshot = json.load(file.readline())
        file.close()
        assert(snapshot != nil, f"Could not decode state snapshot in {self.log_path}")
        return snapshot
    end

    def _queue_next_module()
        var command = "Backlog BrRestart; Delay 2; tools test " .. self.run_id
        logger.info(f"TESTING queued run={self.run_id} remaining={size(self.remaining)}")
        tasmota.cmd(command)
    end

    def _load_module()
        for name: introspect.members(nil)
            if string.startswith(name, self.current_suite .. "_") && type(global.member(name)) == "function"
                global.setmember(name, nil)
            end
        end

        assert(load(self.current_module), f"Could not load {self.current_module}")
        self.current_cases = []
        for name: introspect.members(nil)
            if string.startswith(name, self.current_suite .. "_")
                var candidate = global.member(name)
                if type(candidate) == "function"
                    self.current_cases.push({"name": name, "function": candidate})
                end
            end
        end
    end

    def _start_module()
        self.current_module = self.remaining[0]
        self.current_suite = string.split(self.current_module, ".")[0]
        self.current_cases = []
        self.case_index = 0
        self.module_started_at = tasmota.millis()
        self.module_heap_before_bytes = tasmota.get_free_heap()
        self.module_result = {
            "passed": 0,
            "failed": 0,
            "duration_ms": 0,
            "heap_free_before_bytes": self.module_heap_before_bytes,
            "heap_free_after_bytes": nil,
            "failures": [],
        }

        try
            self._load_module()
        except .. as error, message
            self.module_result["failed"] = 1
            self.module_result["error"] = str(error)
            self.module_result["message"] = str(message)
            self._finish_module()
            return
        end

        if size(self.current_cases) == 0
            self.module_result["failed"] = 1
            self.module_result["error"] = "no_tests"
            self.module_result["message"] = "No test functions discovered in " .. self.current_module
            self._finish_module()
            return
        end

        logger.info(f"TESTING run={self.run_id} module={self.current_module} cases={size(self.current_cases)}")
        self._schedule_case()
    end

    def _schedule_case()
        self.current_timer = tools.callbacks.Timer(RUNNER_CASE_DELAY_MS, /value data->self._run_next_case(), nil)
        self.registry.add(self.current_timer, nil)
    end

    def _run_next_case()
        self.registry.remove(self.current_timer.id)
        self.current_timer = nil

        var test_case = self.current_cases[self.case_index]
        var test_name = test_case["name"]
        var heap_before = tasmota.get_free_heap()
        var started_at = tasmota.millis()
        var passed = false
        var error_name = nil
        var error_message = nil
        try
            test_case["function"]()
            passed = true
        except .. as error, message
            error_name = str(error)
            error_message = str(message)
        end
        var duration_ms = tasmota.millis() - started_at
        var heap_after = tasmota.get_free_heap()
        if passed
            self.module_result["passed"] += 1
            logger.info(f"PASS {self.current_module}.{test_name} duration={duration_ms}ms heap={heap_before}->{heap_after}B")
        else
            self.module_result["failed"] += 1
            self.module_result["failures"].push({"name": test_name, "error": error_name, "message": error_message})
            logger.info(f"FAIL {self.current_module}.{test_name} {error_name}: {error_message} duration={duration_ms}ms heap={heap_before}->{heap_after}B")
        end
        test_case["function"] = nil
        self.case_index += 1

        if self.case_index == size(self.current_cases)
            self._finish_module()
        else
            self._schedule_case()
        end
    end

    def _clear_current_module()
        var function_prefix = self.current_suite .. "_"
        for name: introspect.members(nil)
            if string.startswith(name, function_prefix) && type(global.member(name)) == "function"
                global.setmember(name, nil)
            end
        end
        self.current_cases = []
        tasmota.gc()
    end

    def _finish_module()
        self.module_result["duration_ms"] = tasmota.millis() - self.module_started_at
        self._clear_current_module()
        self.module_result["heap_free_after_bytes"] = tasmota.get_free_heap()
        self.results[self.current_module] = self.module_result

        var next_remaining = []
        var index = 1
        while index < size(self.remaining)
            next_remaining.push(self.remaining[index])
            index += 1
        end
        self.remaining = next_remaining
        self._write_snapshot()

        logger.info(f"MODULE {self.current_module}: {self.module_result[\"passed\"]} passed, {self.module_result[\"failed\"]} failed; remaining={size(self.remaining)}")
        if size(self.remaining) == 0
            self._print_report()
        else
            self._queue_next_module()
        end
    end

    def _print_report()
        var total_passed = 0
        var total_failed = 0
        for module_path: self.results.keys()
            var module_result = self.results[module_path]
            total_passed += module_result["passed"]
            total_failed += module_result["failed"]
            logger.info(f"{module_path}: {module_result[\"passed\"]} passed, {module_result[\"failed\"]} failed")
        end
        logger.info(f"Tests complete: {total_passed} passed, {total_failed} failed in {size(self.results)} modules")
    end

    def start()
        if path.exists(self.log_path)
            self.state = self._read_snapshot()
            self.remaining = self.state["remaining"]
            self.results = self.state["results"]
            if size(self.remaining) == 0
                self._print_report()
                return
            end
            self._start_module()
            return
        end

        self._initialize_state()
        self._write_snapshot()
        logger.info(f"TESTING gathered {size(self.remaining)} modules for run={self.run_id}")
        if size(self.remaining) == 0
            self._print_report()
        else
            self._queue_next_module()
        end
    end
end

var mod = module("tools_testing")
mod.Runner = Runner
mod.Spy = Spy
mod.assert_true = assert_true
mod.assert_false = assert_false
mod.assert_equal = assert_equal
mod.assert_near = assert_near
mod.assert_not_nil = assert_not_nil
mod.assert_raises = assert_raises
mod.parametrize = parameterize
mod.with_stub = with_stub
return mod
