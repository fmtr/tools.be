# Quick start

Berry Tools is a shared utility package for the Berry runtime in Tasmota. Berry is supported on Tasmota32 devices.

## Install from a URL

In the Tasmota Berry console, download the TAPP to the device filesystem. `tasmota.urlfetch()` returns the number of bytes downloaded (or a negative value on failure). Restart only when the download succeeds:

```berry
var downloaded_bytes = tasmota.urlfetch("https://fmtr.link/be/tools.tapp", "/tools.tapp")
if downloaded_bytes > 0
    print(f"Downloaded {downloaded_bytes} bytes; restarting to load tools.tapp")
    tasmota.cmd("Restart 1")
else
    print(f"TAPP download failed: {downloaded_bytes}")
end
```

A Berry list literal is not a sequencing or conditional construct: every element is evaluated. I verified this on the Tasmota target with `[false, print("second element ran")]`; the print still ran. Use `if` to guard success actions as above. Current Tasmota `tasmota.urlfetch()` follows HTTP redirects, which allows the short URL to resolve to the release asset; older firmware may differ.

`urlfetch()` downloads the file; it does not validate the archive. `Restart 1` restarts the Tasmota device, after which the `.tapp`'s `autoexec.be` runs. Open the Berry console again and import the package:

```berry
import tools
print(tools.version)
```

## First use

Modules are loaded lazily when accessed. For example, callback registrations and timer helpers are available through `tools.callbacks`:

```berry
var callbacks = tools.callbacks
```

See [Module reference](modules/index.md) for the package API and [Testing](testing.md) for running its Berry test suite.
