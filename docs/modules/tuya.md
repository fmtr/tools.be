# `tools.tuya`

This module builds and sends Tasmota Tuya commands.

- `build_command(type_id, dp_id, data)` returns a command string in the form `TuyaSend<type_id> <dp_id>,<data>`.
- When `type_id` is integer `1`, `data` is first passed through `tools.converter.to_bool()` and converted to integer `0` or `1`.
- `send(type_id, dp_id, data)` passes the command to `tasmota.cmd()` and returns the command response.

```berry
import tools
var command = tools.tuya.build_command(1, 3, true)
print(command)
```

Only use datapoint IDs and payload types that match the actual device's Tuya protocol. This helper does not validate the device datapoint schema.
