# Testing

The test runner and package self-tests are in `module/`. Test files are flat UFS files named `<prefix>_test_<module>.be`; test functions begin with that file's stem and an underscore.

Loose-file development and the development channel reapply the configured nonzero `SerialLog` level at startup. Tasmota clears its serial log timeout when a level is set. The package does not turn on disabled logging. Use `SerialLog 2` on a development console to see info-level test results.

## Console command

The package registers a raw Tasmota console command named `tools` during startup. Registration does not import the `tools` package; the `test` subcommand imports it when invoked.

Start the full suite:

```console
tools test
```

Run selected modules by giving their exact flat filename stems (without `.be`) as a comma-separated list:

```console
tools test --modules tools_test_converter,tools_test_testing
```

The command returns the run ID. A new run skips IDs whose snapshot already exists; only an explicit ID resumes an old run. Resume that run after a Berry VM restart with:

```console
tools test <run_id>
```

The runner uses this same command to continue between modules. The chosen module list is stored in the run snapshot, so resume does not need it again.

## Berry API

From Berry code, call the runner class method directly:

```berry
import tools
var run_id = tools.testing.Runner.run("tools", ["tools_test_converter", "tools_test_testing"], nil)
```

`Runner.run(prefix, modules, run_id)` matches files named `<prefix>_test_*.be`. `modules` is `nil` to select every match or a list of exact filename stems. Pass `nil` for `run_id` to generate an eight-character lowercase hexadecimal ID derived from a UUID; `Runner.run()` returns it.

The runner gathers the selected flat filenames and writes the initial snapshot before starting any tests. It then runs one module per Berry VM and queues `BrRestart` itself between modules.

## Run state file

Each run writes a single JSON file at `/testing_<prefix>_<run_id>.json`. It contains one complete state snapshot with the fields `run_id`, `prefix`, `remaining`, and `results`. For each update, the runner writes a temporary file, flushes it, then reads it back in bounded chunks to verify its size and content before renaming it over the snapshot; a short or corrupt write therefore cannot truncate the previous checkpoint. The initial snapshot has all selected modules in `remaining` and an empty `results` map:

```json
{"run_id":"demo","prefix":"tools","remaining":["tools_test_alpha.be","tools_test_beta.be"],"results":{}}
```

After a module finishes, its filename is removed from `remaining` and its result is added to `results`:

```json
{"run_id":"demo","prefix":"tools","remaining":["tools_test_beta.be"],"results":{"tools_test_alpha.be":{"passed":2,"failed":1,"duration_ms":41,"heap_free_before_bytes":88000,"heap_free_after_bytes":86000,"failures":[{"name":"tools_test_alpha_rejects_bad_value","error":"assert_failed","message":"expected rejection"}]}}}
```

Each module result stores pass/fail counts, duration, heap before/after, and failure details; successful case names remain in serial output to keep snapshots compact. An empty `remaining` list means the run is complete. The runner prints the aggregate report and leaves the final snapshot in the file. After each intentional Berry VM restart, it reads the JSON snapshot to continue. Device-reset recovery is not part of this runner.

## Parameterized cases

Use `tools.testing.parametrize(base_name, cases, callback)` to register each row as a separate test. Each row has a unique `name` and a `values` list. Berry's `call(callback, values)` passes each list element as a positional argument, so give the callback matching parameters:

```berry
import tools
var testing = tools.testing

testing.parametrize("example_test_parser_even_value", [
    {"name": "small", "values": [4, true]},
    {"name": "large", "values": [22, true]},
], def(value, expected)
    assert(testing.assert_equal(value % 2 == 0, expected, "even result"))
end)
```

## Spies and temporary stubs

`Spy.callback(name)` returns a plain function that records its positional arguments. `testing.with_stub(target, member_name, replacement, callback)` replaces an existing member for the duration of a callback and restores it on both success and exception:

```berry
var spy = testing.Spy()
spy.stub("send", false)
var result = testing.with_stub(service, "send", spy.callback("send"), def()
    return service.send("sample-payload")
end)
assert(spy.assert_called("send", ["sample-payload"], 1))
```

Use these helpers instead of manually changing module or global members in a test. Other helpers include `assert_true`, `assert_false`, `assert_equal`, `assert_near`, `assert_not_nil`, and `assert_raises`.

The package tests execute on a Tasmota Berry VM and may call live Tasmota APIs. Run them on a development device, not a production device.
