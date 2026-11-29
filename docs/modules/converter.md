# `tools.converter`

The converter maps values to Berry booleans and Tasmota's string representation of booleans.

- `to_bool(value)` converts the value to a string, lowercases it, and returns true only for `true`, `1`, or `ON` (case-insensitive). Other values return false.
- `from_bool(value)` applies the same conversion and returns the package constants `ON` or `OFF`.

```berry
import tools
var enabled = tools.converter.to_bool("On")
var relay_command_value = tools.converter.from_bool(false)
```

Because conversion uses the string form, values such as numeric `1` and string `"1"` are true; numeric `0`, `nil`, and unrecognized strings are false. This helper treats unrecognized input as false rather than reporting a parse error.
