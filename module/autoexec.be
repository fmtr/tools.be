import sys

var wd = tasmota.wd
for subdir: ['']
    var entry = subdir ? f'{wd}/{subdir}' : wd
    if sys.path().find(entry) == nil
        sys.path().push(entry)
    end
end

TAPP_METADATA = global.TAPP_METADATA != nil ? global.TAPP_METADATA : {}
var metadata = {
    'path': wd,
    'import': false,
    'channel_id': nil,
    'version': '1.0.0-alpha.6',
}
TAPP_METADATA['tools'] = metadata
if metadata['import']
    import tools
    global.tools = tools
end

import tools_autoexec
tools_autoexec.autoexec(metadata)
