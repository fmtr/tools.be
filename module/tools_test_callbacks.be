import tools

var testing = tools.testing

def tools_test_callbacks_replacement_survives_old_rule_removal()
    var registry = tools.callbacks.Registry()
    var spy = testing.Spy()
    var trigger = 'SampleAudit#Value'
    var id = 'replace-me'
    var old = registry.add(tools.callbacks.Rule(trigger, spy.callback('old'), id))
    var current = registry.add(tools.callbacks.Rule(trigger, spy.callback('current'), id))
    registry.add(current)
    tasmota.exec_rules('{"SampleAudit":{"Value":42}}', true)
    registry.remove_all()
    tasmota.exec_rules('{"SampleAudit":{"Value":99}}', true)
    testing.assert_equal(spy.count('old'), 0, 'replaced rule stayed disabled')
    testing.assert_equal(spy.count('current'), 1, 'replacement active exactly once')
end

def tools_test_callbacks_registry_tracks_and_removes_timer()
    var registry = tools.callbacks.Registry()
    var fired = false
    var timer = tools.callbacks.Timer(60000, def() fired = true end, "sample-test-timer")
    registry.add(timer, nil)
    var found = registry.get("sample-test-timer")
    registry.remove("sample-test-timer")

    assert(testing.assert_true(found == timer, "registered timer lookup"))
    assert(testing.assert_false(timer.enabled, "removed timer disabled"))
    assert(testing.assert_false(registry.data.contains("sample-test-timer"), "removed timer absent from registry"))
    assert(testing.assert_false(fired, "long-delay timer did not fire during removal"))
end
