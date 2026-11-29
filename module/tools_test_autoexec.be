# Exercises the raw command callback without starting a test run.
import tools
import tools_autoexec

var testing = tools.testing

def tools_test_autoexec_command_callback_handles_unknown_subcommand()
    var result = tools_autoexec.command("tools", 0, "unsupported", nil)
    assert(testing.assert_equal(result, nil, "unknown subcommand response"))
end
