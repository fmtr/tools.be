# Quick start

Berry Tools is a shared utility package for Tasmota32 devices.

## Install from a URL

In the Berry console, fetch the archive under a temporary name. Current Tasmota `urlfetch()` follows redirects and returns the HTTP status, **not** the number of bytes written. It raises for a non-200 response. Check the downloaded file before installing it.

```berry
import path
tasmota.urlfetch("https://fmtr.link/be/tools.tapp", "/tools.download")
```

After verifying the archive, rename it and restart the **device**, not just the Berry VM:

```berry
if path.rename("/tools.download", "/tools.tapp")
    tasmota.cmd("Restart 1")
end
```

After startup, `import tools` and read `tools.version`. Modules such as `tools.callbacks` load on demand. See the [module reference](modules/index.md) and [testing guide](testing.md).
