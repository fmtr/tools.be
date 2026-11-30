var DEVICE_NAME = 'DeviceName'

def get_device_name()
    var name = tasmota.cmd(DEVICE_NAME).find(DEVICE_NAME)
    if !name
        raise "Couldn't get device name"
    end
    return name
end

def get_uptime_sec()
    #- Status reports elapsed seconds across millis() wraparound. -#
    return tasmota.cmd('Status 11')['StatusSTS']['UptimeSec']
end

def get_current_version_tasmota()
    #- Decode Tasmota's packed version, omitting the fourth component for releases. -#
    var version = tasmota.version()
    var base = f'{(version >> 24) & 255}.{(version >> 16) & 255}.{(version >> 8) & 255}'
    var build = version & 255
    return build ? f'{base}.{build}' : base
end

def get_memory_kb()
    return tasmota.memory('heap_free')
end

var mod = module('tools_platform')
mod.get_device_name = get_device_name
mod.get_uptime_sec = get_uptime_sec
mod.get_memory_kb = get_memory_kb
mod.get_current_version_tasmota = get_current_version_tasmota
return mod
