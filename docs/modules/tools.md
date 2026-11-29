# `tools`

`tools` is the package's public entry point. It provides a read-only lazy interface; modules are imported when a member is first accessed rather than all at once. This keeps initial imports light on the device.

## Version

`tools.version` and `tools.VERSION` return the version from the TAPP metadata initialized by the package startup script. They are properties, not functions:

```berry
import tools
print(tools.version)
```

## Modules

The public module names are listed on the [module index](index.md). For example, `tools.mqtt` loads `tools_mqtt`, while `tools.callbacks` loads `tools_callbacks`. The interface also exposes `config`, `constants`, `converter`, `iterator`, `lazy_import`, `logger`, `logging`, `module`, `network`, `packaging`, `platform`, `random`, `testing`, `tuya`, `update`, `web`, and `compile`.

Accessing a module may run that module's initialization code. For example, `tools.random` seeds Berry's random generator when imported, and `tools.logger` constructs the shared logger instance.

## Startup requirement

The package's `autoexec.be` adds the TAPP archive path to Berry's module search path and initializes `global.TAPP_METADATA['tools']`. Load the TAPP normally before importing `tools`; when developing from loose files, load the startup script first so modules that read package metadata can resolve the version.
