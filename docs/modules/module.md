# `tools.module`

`tools.module.create_module(module_or_name, classes)` creates or retrieves a Berry module and exports the supplied class or classes under their class names. `module_or_name` may be an existing module object or a string module name. `classes` may be omitted, one class, or a list of classes.

```berry
import tools
class ExampleRecord
    var value
    def init(value)
        self.value = value
    end
end

var target = tools.module.create_module("example_records", ExampleRecord)
var record = target.ExampleRecord("spruce")
```

The helper uses Berry introspection to set each class member on the module and returns that module. If the module already has a member with the same class name, it is replaced.
