# `tools.callbacks`

This module adapts Tasmota's event APIs into registration objects. Creating a registration enables it immediately; retain the registration or its ID so it can later be removed.

## Registration classes

| Class | Tasmota API | Callback data |
| --- | --- | --- |
| `Rule(trigger, callback, id, is_json)` | Rule registration | `value` and a data map containing the registration ID, raw value, trigger, and message. |
| `MqttSubscription(topic, callback, id, is_json)` | MQTT subscription | `value` and a data map containing topic, code, raw text, and bytes. JSON decoding defaults to enabled. |
| `Cron(expression, callback, id, is_json)` | Cron registration | `nil` and data containing `current` and `next`. |
| `Timer(delay_ms, callback, id, is_json)` | One-shot Tasmota timer | `nil` and registration data. |

For `Rule`, the default `is_json` is false. For `MqttSubscription`, it is true. When enabled, the registration decodes the raw value with `json.load()` before calling the user callback. The raw value remains in the data map. Invalid JSON parses to `nil`.

A callback passed to `Rule` or `MqttSubscription` receives `(value, data)`. Cron and Timer registrations also invoke their user callback with `(value, data)`; their `value` is `nil`, so use the data map for the event-specific fields.

```berry
import tools
var registry = tools.callbacks.Registry()
var timer = tools.callbacks.Timer(5000, def(value, data)
    print("Timer fired")
end, "sample-timer")
registry.add(timer, nil)
```

## `Registry`

`Registry()` tracks registrations by ID:

- `add(registration, nil)` stores an existing registration object. `add(trigger, callback)` wraps a trigger and callback in a `Rule`.
- `add` returns the stored registration. Re-adding the same object does not register twice; adding a different one under the same ID leaves only the replacement active. `enable()` and `disable()` are idempotent. A one-shot timer becomes disabled before its callback, so the callback can rearm it.
- `get(id)` returns the registration; `disable(id)` disables it but keeps it in the registry; `remove(id)` disables it and removes it.
- `disable_all()` and `remove_all()` apply the corresponding operation to every stored registration.

An omitted ID for a `Rule` creates a UUID. `MqttSubscription` uses its topic as its ID; disabling or removing it unsubscribes that topic, so coordinate multiple consumers of the same topic.

Timer and Cron registrations use Tasmota's scheduler and are not real-time guarantees. Keep callbacks brief. Remove registrations when their owner is done with them.
