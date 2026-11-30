import tools

var testing = tools.testing

testing.parametrize("tools_test_logging_level_names", [
    {"name": "none", "values": [0, "NONE"]},
    {"name": "error", "values": [1, "ERROR"]},
    {"name": "info", "values": [2, "INFO"]},
    {"name": "debug", "values": [3, "DEBUG"]},
    {"name": "debug_more", "values": [4, "DEBUG_MORE"]},
], def(level, expected_name)
    assert(testing.assert_equal(tools.logging.Logger.get_level_name(level), expected_name, "level name"))
end)

def tools_test_logging_threshold_applies_before_both_sinks()
    class RecordingLogger: tools.logging.Logger
        var sink
        def emit(text, level, mirror)
            self.sink(text, level, mirror)
        end
    end
    var spy = testing.Spy()
    var logger = RecordingLogger('capture', tools.logging.Logger.INFO, false)
    logger.sink = spy.callback('emit')
    logger.info(['one', 'two'], true)
    logger.debug('suppressed', true)
    logger.level = logger.NONE
    logger.error('also suppressed')
    spy.assert_called('emit', ['CAPTURE: one two', logger.INFO, true], 1)
end

def tools_test_logging_logger_configuration()
    var logger = tools.logging.Logger("sample-prefix", tools.logging.Logger.INFO, false)
    assert(testing.assert_equal(logger.prefix, "SAMPLE-PREFIX", "normalized prefix"))
    assert(testing.assert_equal(logger.level, tools.logging.Logger.INFO, "configured level"))
    assert(testing.assert_false(logger.log_repl, "repl output disabled"))
end
