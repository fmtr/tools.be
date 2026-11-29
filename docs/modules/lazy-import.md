# `tools.lazy_import`

This is the lower-level machinery used by `tools` to expose module members lazily. Most application code should access the existing package interface (`tools.mqtt`, `tools.callbacks`, and so on) rather than creating a custom lazy module.

## Helpers

- `create_monad(name, object)` creates or retrieves a Berry module and installs an `init` method that returns the captured object.
- `DynamicClassReadOnly` resolves names through its class-level `MEMBERS` map. Accessing a missing name imports `undefined`, allowing Berry's normal undefined-member error to surface.
- `LazyImportInterface` extends `DynamicClassReadOnly`; subclasses provide a static `NAME` and `MEMBERS`, then call `create_module()` to make the lazy module.

The interface is read-only by design: member resolution is delegated to the declared map rather than assigning a public field for every lazy import. This module is useful when authoring another small Berry package with deferred module imports.
