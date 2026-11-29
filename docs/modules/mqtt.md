# `tools.mqtt`

This module derives topics from the device's Tasmota configuration and publishes structured JSON.

## Topic helpers

- `get_topic()` reads the configured Tasmota `Topic` and replaces the `%06X` pattern with the last six hexadecimal digits of the device MAC address, through `tools.network.get_mac_last_six()`.
- `get_topic_lwt()` reads `FullTopic` and `Prefix3`, substitutes `%topic%` and `%prefix%`, removes trailing `/` separators, and appends `/LWT`.

These functions rely on successful Tasmota command responses and the configured topic masks; they do not provide a package-wide hard-coded topic fallback.

## JSON publishing

`publish_json(topic, data, retain)` serializes the Berry map/list/value with `json.dump()` and calls `mqtt.publish(topic, payload, retain)`. Use a clear topic and make the retained-message choice explicit for state that may become stale.

```berry
import tools
var published = tools.mqtt.publish_json("stat/example/SENSOR", {"temperature": 21.5}, false)
```

The function returns the result from `mqtt.publish()`. Subscriptions and callback registration are handled by [`tools.callbacks.MqttSubscription`](callbacks.md).
