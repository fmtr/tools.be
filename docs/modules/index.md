# Module reference

The `tools` package exposes a lazy interface: importing `tools` does not import every helper module. Accessing `tools.<name>` loads that module on first use. Berry is supported on Tasmota32 firmware.

## Public modules

| Module | Purpose |
| --- | --- |
| [`tools`](tools.md) | Main lazy interface and package version. |
| [`callbacks`](callbacks.md) | Tasmota rules, timers, MQTT subscriptions, cron registrations, and their registry. |
| [`compile`](compile.md) | Evaluate Berry expressions at runtime. |
| [`config`](config.md) | Package development-channel flag. |
| [`constants`](constants.md) | Package identity and Tasmota constants. |
| [`converter`](converter.md) | Tasmota-style boolean conversion. |
| [`iterator`](iterator.md) | Small list, string, map, and enumeration helpers. |
| [`lazy_import`](lazy-import.md) | Building custom lazy Berry modules. |
| [`logger`](logger.md) | Shared package logger instance. |
| [`logging`](logging.md) | Logger class and severity methods. |
| [`module`](module.md) | Export classes from a Berry module. |
| [`mqtt`](mqtt.md) | Configured topic helpers and JSON publishing. |
| [`network`](network.md) | Device MAC address formats. |
| [`packaging`](packaging.md) | Parse metadata from TAPP member paths. |
| [`platform`](platform.md) | Read basic device and firmware status. |
| [`random`](random.md) | Generate random real and integer values. |
| [`testing`](testing.md) | Test runner, assertions, parameterized cases, spies, and progress. |
| [`tuya`](tuya.md) | Build and send Tuya commands. |
| [`update`](update.md) | Download TAPP releases and request a device restart. |
| [`web`](web.md) | HTTP reads, downloads, redirects, and asynchronous downloader. |

The source modules `tools_autoexec` and `tools_version` support TAPP startup and version metadata; they are implementation details, not members of the public `tools` interface. For installing the package, see [Quick start](../quick-start.md). For runner usage and interpreting test output, see [Testing](../testing.md).
