# `tools.compile`

`tools.compile.evaluate(code)` compiles the supplied Berry expression as a `return` expression and returns its value:

```berry
import tools
var value = tools.compile.evaluate("6 * 7")
print(value)
```

The argument is executable Berry code, not data. Do not pass strings from an untrusted or user-controlled source; this helper is not a sandbox. Compilation errors and runtime errors propagate to the caller.
