# `tools.iterator`

These helpers provide small, explicit operations over Berry strings, lists, maps, and iterables. The module does not alter the input collections unless the function says it does.

| Function | Behavior |
| --- | --- |
| `to_chars(text)` | Returns a list of indexed string units. Berry string indexing is byte-oriented, not Unicode-grapheme aware. |
| `set_default(map, key, value)` | Adds `value` only when `map` does not contain `key`; returns the same map. |
| `reverse_map(map)` | Builds a new map with values as keys and keys as values. Duplicate values overwrite earlier entries. |
| `get_keys(map)` | Returns the map's keys as a list; map iteration order is unspecified. |
| `update_map(map, updates)` | Copies non-`nil` values from `updates` into `map`; returns the mutated map. A `nil` update is ignored, not used to clear a key. |
| `enumerate(iterable)` | Returns a list of `EnumeratedValue` objects, each with `.i` and `.value`. Indices start at zero. |
| `get_list(list, index, default)` | Returns the item when `index` is in range, otherwise returns `default` (which defaults to `nil`). |

`get_list` is intended for nonnegative indices. Its bounds check only checks the upper bound, so negative indices are passed through to Berry list indexing; use nonnegative indices when you need a predictable default for out-of-range access.

```berry
import tools
var entries = tools.iterator.enumerate(["cedar", "maple"])
print(entries[1].i)
print(entries[1].value)
```
