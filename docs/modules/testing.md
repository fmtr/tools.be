# Testing

`tools.testing` provides assertions, spies, parameterized tests, and a module-by-module runner for Tasmota Berry test files.

## Console entrypoint

Startup registers the raw Tasmota console command `tools` without importing the package. Its `test` subcommand imports `tools` on demand:

```console
tools test
tools test --modules tools_test_alpha,tools_test_beta
tools test <run_id>
```

The module option is a comma-separated list of exact flat UFS filename stems (without `.be`). The command returns the run ID. Resume with `tools test <run_id>`; the selected modules are recovered from the saved state.

## Berry API

```berry
import tools
var run_id = tools.testing.Runner.run("tools", ["tools_test_alpha", "tools_test_beta"], nil)
```

`Runner.run(prefix, modules, run_id)` selects flat files named `<prefix>_test_*.be`. `modules` is `nil` to include all matches or a list of exact module stems. Pass `nil` for `run_id` to generate an eight-character lowercase hexadecimal ID derived from a UUID; `Runner.run()` returns it. The runner writes an initial snapshot, runs one module per Berry VM, and queues `BrRestart` plus the same console command between modules.

Each run stores its current state in a JSON file, `/testing_<prefix>_<run_id>.json`. The file contains one complete snapshot with `run_id`, `prefix`, `remaining` flat module filenames, and a `results` map keyed by completed module filename. The initial snapshot has an empty `results` map. After each module completes, the runner writes an updated snapshot to a temporary file, flushes it, and reads it back in bounded chunks to verify its size and content before renaming it over the previous one: that module is removed from `remaining` and its summary is added to `results`. Results retain per-module pass/fail counts, duration, heap before/after, and failure details; successful case names remain in serial output to keep the snapshot compact. An empty `remaining` list means the run is complete; the runner prints the summary and leaves the final snapshot in the file.

After each intentional Berry VM restart, the runner reads the state file to continue. This is not automatic recovery after a device reset.

## Test utilities

- `parametrize(base_name, cases, callback)` creates a global test function for each `{name, values}` row and calls `callback` with the row's values as positional arguments.
- `Spy()` records calls. `member(name)` provides a method-like stub; `callback(name)` provides a plain callback stub. `count(name)` counts calls regardless of arguments, `stub(name, result)` sets the return value, `assert_called(name, expected_args, expected_count)` checks calls, and `reset()` clears recorded calls.
- `with_stub(target, member_name, replacement, callback)` replaces an existing member for the callback's duration, restores it on success or error, and returns the callback result.
- Assertions: `assert_true`, `assert_false`, `assert_equal`, `assert_near`, `assert_not_nil`, and `assert_raises`.

The package tests execute on a Tasmota Berry VM and may call live Tasmota APIs. Run them on a development device, not a production device.
