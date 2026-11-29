# `tools.random`

`get_random()` returns a real value in `[0, 1)`. One or two arguments select a range:

- `get_random(max)` returns an integer from `0` through `max`, inclusive, when `max` is an integer.
- `get_random(min, max)` returns an integer over the inclusive range when both bounds are integers.
- If either bound is real, the result is a real number from the lower bound up to, but not including, the upper bound.
- Reversed bounds are swapped. With no bounds, the function returns the unit-interval real value.

The random generator is seeded from `tasmota.millis()` when the module is first imported. Do not use it for security-sensitive tokens or cryptographic purposes.

```berry
import tools
var index = tools.random.get_random(0, 4)
var fraction = tools.random.get_random()
```
