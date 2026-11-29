# `tools.platform`

These helpers read basic properties from Tasmota console-command responses:

| Function | Result |
| --- | --- |
| `get_device_name()` | `DeviceName` from the `DeviceName` command. |
| `get_uptime_sec()` | `UptimeSec` from `Status 11`. |
| `get_current_version_tasmota()` | Firmware version from `Status 2`. If the version includes the recognized `(tasmota32)` or `(tasmota)` suffix, the suffix is removed. |
| `get_memory_kb()` | `Heap` from `Status 4`, in the units reported by Tasmota (the helper name describes it as KB). |

The first three lookup helpers raise when their expected status field is absent, except the version lookup returns the firmware string or `Unknown` as provided by the command. The memory helper returns the status field as-is and uses `Unknown` when that field is missing.

```berry
import tools
print(tools.platform.get_device_name())
print(tools.platform.get_uptime_sec())
```

These are live device readings, not cached package constants.
