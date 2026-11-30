# `tools.logging`

`tools.logging.Logger(prefix, level, log_repl)` creates a logger instance. Its severity constants are:

| Constant | Value |
| --- | ---: |
| `NONE` | 0 |
| `ERROR` | 1 |
| `INFO` | 2 |
| `DEBUG` | 3 |
| `DEBUG_MORE` | 4 |

Use the named methods `error(messages, log_repl)`, `info(...)`, `debug(...)`, and `debug_more(...)`, or call `log(messages, level, log_repl)` directly. `none(...)` does nothing. A scalar message is wrapped as a one-element list; a list of messages is joined with spaces. `log_repl` overrides the instance's setting for one call; by default the instance also prints to the Berry console.

```berry
import tools
var logger = tools.logging.Logger("sensor", tools.logging.Logger.INFO, false)
logger.info("Reading available")
```

The implementation passes the selected severity to Tasmota's `log()` function. `level` is a verbosity ceiling: `INFO` admits errors and information but suppresses debug messages at both sinks. `NONE` silences the logger. `Logger.get_level_name(level)` returns the corresponding label from `LEVEL_NAMES` and expects a valid level index.

For the package-wide instance, see [`tools.logger`](logger.md).
