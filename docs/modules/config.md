# `tools.config`

`tools.config.Config` currently exposes one class-level setting:

- `Config.IS_DEVELOPMENT` is true when the package version string contains `development`; otherwise it is false.

```berry
import tools
if tools.config.Config.IS_DEVELOPMENT
    print("Development package")
end
```

This is a package-build/channel indicator, not a general user-configuration store. The module does not read or persist device settings.
