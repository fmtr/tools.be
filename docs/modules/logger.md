# `tools.logger`

`tools.logger.logger` is the shared `tools.logging.Logger` instance used by package modules. Its prefix comes from `tools.constants.NAME_SHORT`; it logs at `DEBUG_MORE` and prints to the Berry console only when the package's `Config.IS_DEVELOPMENT` flag is true.

```berry
import tools
tools.logger.logger.info("Package event")
```

Use this instance when you want package-consistent logging. To use another prefix or console-output setting, instantiate `tools.logging.Logger` directly.
