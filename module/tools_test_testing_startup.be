import string
import tools
var testing = tools.testing

def tools_test_testing_startup_gathers_only_selected_flat_modules()
    var runner = testing.Runner("sample", ["sample_test_alpha", "sample_test_gamma"], "gather")
    var gathered = runner._filter_modules([
        "sample_test_alpha.be",
        "sample_test_beta.be",
        "sample_test_gamma.be",
        "other_test_delta.be",
        "sample_test_notes.txt",
    ])

    assert(testing.assert_equal(size(gathered), 2, "only selected matching module files are gathered"))
    assert(testing.assert_equal(gathered[0], "sample_test_alpha.be", "first selected path is flat"))
    assert(testing.assert_equal(gathered[1], "sample_test_gamma.be", "second selected path is flat"))
end

def tools_test_testing_startup_empty_selection_produces_empty_state()
    var runner = testing.Runner("sample", ["sample_test_absent"], "empty")
    runner.remaining = runner._filter_modules(["sample_test_present.be"])
    runner.results = {}
    var state = runner._snapshot()

    assert(testing.assert_equal(size(state["remaining"]), 0, "no matching modules remain"))
    assert(testing.assert_equal(size(state["results"]), 0, "empty selection has no results"))
end

def tools_test_testing_startup_run_filename_uses_prefix_and_identifier()
    var runner = testing.Runner("sample", nil, "run-17")
    assert(testing.assert_equal(runner.log_path, "/testing_sample_run-17.json", "per-run file path"))
end

def tools_test_testing_startup_runner_class_method_creates_snapshot()
    import json

    var run_id = testing.Runner.run("sample", [], nil)
    var id_parts = string.split(run_id, "-")
    var log_path = "/testing_sample_" .. run_id .. ".json"
    assert(testing.assert_equal(size(run_id), 36, "generated run ID has UUID length"))
    assert(testing.assert_equal(size(id_parts), 5, "generated run ID has UUID groups"))
    assert(testing.assert_equal(size(id_parts[0]), 8, "first UUID group length"))
    assert(testing.assert_equal(size(id_parts[1]), 4, "second UUID group length"))
    assert(testing.assert_equal(size(id_parts[2]), 4, "third UUID group length"))
    assert(testing.assert_equal(size(id_parts[3]), 4, "fourth UUID group length"))
    assert(testing.assert_equal(size(id_parts[4]), 12, "fifth UUID group length"))
    var file = open(log_path, "r")
    var state = json.load(file.readline())
    file.close()

    assert(testing.assert_true(run_id != nil, "runner generates an ID"))
    assert(testing.assert_equal(state["run_id"], run_id, "runner returns generated ID"))
    assert(testing.assert_equal(size(state["remaining"]), 0, "empty selection completes"))
    tasmota.cmd("UfsDelete testing_sample_" .. run_id .. ".json")
end
