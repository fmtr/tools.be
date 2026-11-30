# `tools.platform`

| Function | Live reading |
| --- | --- |
| `get_device_name()` | Configured `DeviceName` (not the network hostname). |
| `get_uptime_sec()` | Elapsed seconds from `Status 11`; unlike `millis()`, this does not wrap after 49 days. |
| `get_current_version_tasmota()` | Numeric firmware version decoded from `tasmota.version()`, without the build name. A nonzero fourth component is retained. |
| `get_memory_kb()` | Native `tasmota.memory('heap_free')`, in KiB. |
