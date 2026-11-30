import tools_logger
import tools_iterator

class EventKey
    static var RAW = 'value_raw'
    static var REGISTRATION = 'registration'
    static var ID = 'id'
end

class Rule
    #- Own a Tasmota registration and normalize its positional callback arguments. -#
    static var DATA_ARGS = [EventKey.RAW, 'trigger', 'message']
    static var IS_JSON_DEFAULT = false
    var trigger, function_raw, id, enabled, is_json

    def init(trigger, function, id, is_json)
        self.trigger = trigger
        self.function_raw = function
        self.is_json = is_json == nil ? self.IS_JSON_DEFAULT : is_json
        self.id = self.get_id(id)
        self.enable()
    end

    def get_data(values)
        var data = {EventKey.REGISTRATION: self, EventKey.ID: self.id}
        var index = 0
        for key: self.DATA_ARGS
            data[key] = tools_iterator.get_list(values, index)
            index += 1
        end
        return data
    end

    def function(*args)
        var data = self.get_data(args)
        var value = data.find(EventKey.RAW)
        if self.is_json
            import json
            value = json.load(value)
        end
        return self.function_raw(value, data)
    end

    def get_id(id)
        if id != nil
            return id
        end
        import uuid
        return uuid.uuid4()
    end

    def tostring()
        return f'{classname(self)}({self.trigger},{self.id})'
    end

    def enable()
        if !self.enabled
            self._enable()
            self.enabled = true
        end
    end

    def disable()
        if self.enabled
            self._disable()
            self.enabled = false
        end
    end

    def _enable()
        tasmota.add_rule(self.trigger, /value trigger message->self.function(value, trigger, message), self.id)
    end

    def _disable()
        tasmota.remove_rule(self.trigger, self.id)
    end
end

class MqttSubscription: Rule
    #- Unsubscribe by topic: the firmware removes all subscribers for that topic. -#
    static var IS_JSON_DEFAULT = true
    static var DATA_ARGS = ['topic', 'code', EventKey.RAW, 'value_bytes']

    def get_id(id)
        return self.trigger
    end

    def _enable()
        import mqtt
        mqtt.subscribe(self.trigger, /topic code raw buffer->self.function(topic, code, raw, buffer))
    end

    def _disable()
        import mqtt
        tools_logger.logger.info(f'Removing all callbacks for topic "{self.trigger}"')
        mqtt.unsubscribe(self.trigger)
    end
end

class Cron: Rule
    static var DATA_ARGS = ['current', 'next']

    def _enable()
        tasmota.add_cron(self.trigger, /current next->self.function(current, next), self.id)
    end

    def _disable()
        tasmota.remove_cron(self.id)
    end

    def get_next()
        return tasmota.next_cron(self.id)
    end
end

class Timer: Rule
    #- A fired one-shot can be armed again from inside its own callback. -#
    static var DATA_ARGS = []

    def _enable()
        tasmota.set_timer(self.trigger, def()
            self.enabled = false
            return self.function()
        end, self.id)
    end

    def _disable()
        tasmota.remove_timer(self.id)
    end
end

class Registry
    #- Track registrations by firmware ID, including bulk cleanup. -#
    var data

    def init()
        self.data = {}
    end

    def add(rule, function)
        if !isinstance(rule, Rule)
            rule = Rule(rule, function)
        end
        var previous = self.data.find(rule.id)
        if previous != nil && previous != rule
            # Both objects auto-register; remove both before arming the replacement.
            rule.disable()
            previous.disable()
            rule.enable()
        end
        self.data[rule.id] = rule
        return rule
    end

    def disable(id)
        self.data[id].disable()
    end

    def remove(id)
        self.disable(id)
        self.data.remove(id)
    end

    def disable_all()
        for id: self.data.keys()
            self.disable(id)
        end
    end

    def remove_all()
        self.disable_all()
        self.data = {}
    end

    def get(id)
        return self.data[id]
    end
end

var mod = module('tools_callbacks')
mod.Rule = Rule
mod.MqttSubscription = MqttSubscription
mod.Cron = Cron
mod.Timer = Timer
mod.Registry = Registry
return mod
