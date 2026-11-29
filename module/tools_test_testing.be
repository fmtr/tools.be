import tools
import path

var testing = tools.testing
var parameterized_names = testing.parametrize("tools_test_testing_parameterized_equality", [
    {"name": "small_integers", "values": [3, 3]},
    {"name": "empty-text", "values": ["", ""]},
    {"name": "zero", "values": [0, 0]},
], def(left, right)
    assert(testing.assert_equal(left, right, "parameterized equality"))
end)

def tools_test_testing_assertion_helpers()
    assert(testing.assert_true(true, "true assertion"))
    assert(testing.assert_false(false, "false assertion"))
    assert(testing.assert_equal("sample-amber", "sample-amber", "equal strings"))
    assert(testing.assert_equal(0, 0, "zero is a valid expected value"))
    assert(testing.assert_near(1.01, 1.0, 0.02, "close reals"))
    assert(testing.assert_not_nil("present", "non-nil value"))
end

def tools_test_testing_assert_raises()
    assert(testing.assert_raises("assert_failed", /->assert(false, "raised sample")))
    assert(testing.assert_raises("assert_failed", /->assert(false, "checked sample"), "checked sample"))
    assert(testing.assert_raises("assert_failed", /->testing.assert_raises("assert_failed", /->nil)))
end

def tools_test_testing_parameterization_registers_named_cases()
    assert(testing.assert_equal(size(parameterized_names), 3, "generated test count"))
    assert(testing.assert_equal(parameterized_names[0], "tools_test_testing_parameterized_equality_small_integers", "first generated name"))
end

def tools_test_testing_spy_records_calls_and_stubs()
    var spy = testing.Spy()
    spy.stub("publish", "queued")
    var result = spy.publish("channel-saffron", "payload-elm")
    assert(testing.assert_equal(result, "queued", "stubbed return value"))
    assert(spy.assert_called("publish", ["channel-saffron", "payload-elm"], 1))
    spy.reset()
    assert(spy.assert_called("publish", [], 0))
end

def tools_test_testing_spy_assertions_reject_wrong_calls()
    var spy = testing.Spy()
    spy.send("message-lilac")
    assert(testing.assert_raises("assert_failed", /->spy.assert_called("send", ["message-silver"], 1)))
    assert(testing.assert_raises("assert_failed", /->spy.assert_called("send", ["message-lilac"], 2)))
end

def tools_test_testing_with_stub_restores_on_return_and_error()
    var target = module("sample_testing_stub_target")
    target.transform = def(value)
        return value * 2
    end
    var spy = testing.Spy()
    spy.stub("transform", "replaced")

    var result = testing.with_stub(target, "transform", spy.callback("transform"), def()
        return target.transform(6)
    end)
    assert(testing.assert_equal(result, "replaced", "stubbed call result"))
    assert(spy.assert_called("transform", [6], 1))
    assert(testing.assert_equal(target.transform(6), 12, "original member restored after return"))

    assert(testing.assert_raises("assert_failed", /->testing.with_stub(target, "transform", spy.callback("transform"), /->assert(false, "stub callback failure"))))
    assert(testing.assert_equal(target.transform(7), 14, "original member restored after callback error"))
end

def tools_test_testing_modules_filters_flat_filenames()
    var all_modules = testing.Runner("sample", nil, "all")
    var selected_modules = testing.Runner("sample", ["sample_test_alpha"], "selected")

    assert(testing.assert_equal(all_modules._selected_module("sample_test_alpha.be"), "sample_test_alpha", "matching flat test filename"))
    assert(testing.assert_equal(all_modules._selected_module("other_test_alpha.be"), nil, "different prefix is excluded"))
    assert(testing.assert_equal(all_modules._selected_module("sample_test_alpha.txt"), nil, "non-Berry file is excluded"))
    assert(testing.assert_equal(selected_modules._selected_module("sample_test_alpha.be"), "sample_test_alpha", "selected module is included"))
    assert(testing.assert_equal(selected_modules._selected_module("sample_test_beta.be"), nil, "unselected module is excluded"))
end

def tools_test_testing_snapshot_contains_selected_modules_and_empty_results()
    var runner = testing.Runner("sample", nil, "snapshot")
    runner.remaining = ["sample_test_alpha.be", "sample_test_beta.be"]
    var snapshot = runner._snapshot()

    assert(testing.assert_equal(snapshot["run_id"], "snapshot", "snapshot run identifier"))
    assert(testing.assert_equal(snapshot["prefix"], "sample", "snapshot prefix"))
    assert(testing.assert_equal(size(snapshot["remaining"]), 2, "initial module queue"))
    assert(testing.assert_equal(size(snapshot["results"]), 0, "initial results map is empty"))
end

def tools_test_testing_replaces_checkpoint_snapshot()
    import json

    var runner = testing.Runner("sample", nil, "checkpoint")
    if path.exists(runner.log_path)
        tasmota.cmd("UfsDelete testing_sample_checkpoint.json")
    end

    runner.remaining = ["sample_test_first.be", "sample_test_second.be"]
    runner._write_snapshot()

    runner.remaining = ["sample_test_second.be"]
    runner.results["sample_test_first.be"] = {
        "passed": 2,
        "failed": 1,
        "duration_ms": 12,
        "heap_free_before_bytes": 88000,
        "heap_free_after_bytes": 86000,
        "failures": [
            {"name": "sample_test_first_rejects_bad_value", "error": "assert_failed", "message": "expected rejection"},
        ],
    }
    runner._write_snapshot()
    assert(testing.assert_false(path.exists(runner.log_path .. ".tmp"), "temporary snapshot was renamed"))

    var file = open(runner.log_path, "r")
    var latest_size = file.size()
    file.close()
    var expected_size = size(json.dump(runner._snapshot())) + 1
    assert(testing.assert_equal(latest_size, expected_size, "checkpoint file stores only current state"))

    var latest = runner._read_snapshot()
    assert(testing.assert_equal(latest["remaining"][0], "sample_test_second.be", "snapshot holds the next module"))
    assert(testing.assert_equal(latest["results"]["sample_test_first.be"]["passed"], 2, "snapshot carries merged results"))
    assert(testing.assert_equal(latest["results"]["sample_test_first.be"]["failures"][0]["message"], "expected rejection", "snapshot retains failure detail"))
    tasmota.cmd("UfsDelete testing_sample_checkpoint.json")
end

def tools_test_testing_snapshot_retries_until_attempt_succeeds()
    import crc
    import json

    var runner = testing.Runner("sample", nil, "retry-case")
    if path.exists(runner.log_path)
        tasmota.cmd("UfsDelete testing_sample_retry-case.json")
    end
    runner.remaining = ["sample_test_next.be"]
    runner.results = {}
    var snapshot_json = json.dump(runner._snapshot()) .. "\n"
    var expected_size = size(snapshot_json)
    var expected_crc = string.format("%08x", crc.crc32(0, bytes().fromstring(snapshot_json)))
    var temp_path = runner.log_path .. ".tmp"
    var attempt_count = 0
    var write_attempt = def(attempt)
        attempt_count += 1
        if attempt_count <= 2
            raise "io_error", "synthetic transient failure"
        end
        return runner._write_snapshot_attempt(temp_path, snapshot_json, expected_size, expected_crc, attempt)
    end

    var successful_attempt = testing.Runner._retry_snapshot_attempts(write_attempt)

    assert(testing.assert_equal(attempt_count, 3, "retry stops after the third attempt succeeds"))
    assert(testing.assert_equal(successful_attempt, 3, "successful attempt number is returned"))
    assert(testing.assert_true(path.rename(temp_path, runner.log_path), "successful retry commits the snapshot"))
    assert(testing.assert_false(path.exists(temp_path), "temporary snapshot is renamed"))
    var saved = runner._read_snapshot()
    assert(testing.assert_equal(saved["run_id"], "retry-case", "committed snapshot preserves run ID"))
    assert(testing.assert_equal(saved["remaining"][0], "sample_test_next.be", "committed snapshot contains expected state"))
    tasmota.cmd("UfsDelete testing_sample_retry-case.json")
end
