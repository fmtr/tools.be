# `tools.packaging`

`tools.packaging.get_metadata(path)` extracts simple metadata from a TAPP member path. It returns a map with:

- `path`: the archive path including its leading slash and `.tapp` suffix, without the member separator `#`;
- `module`: the archive basename;
- `extras`: a list of optional extras between brackets (`[]` for empty brackets), or `nil` when brackets are absent.

For example, `/sample_driver[BLE,DISPLAY].tapp#` yields the archive path `/sample_driver[BLE,DISPLAY].tapp`, module name `sample_driver`, and extras `["BLE", "DISPLAY"]`.

The parser accepts the naming pattern implemented in the package, including letters, digits, underscore, comma, period, and hyphen in archive names. A path that does not match the `.tapp#` form returns a map whose fields are `nil`; it does not inspect the archive contents or validate the extras names against a firmware build.

```berry
import tools
var meta = tools.packaging.get_metadata("/sample_driver[BLE,DISPLAY].tapp#")
print(meta["module"])
```
