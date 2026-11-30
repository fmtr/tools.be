import string
import tools_constants as constants

var MAC = 'mac'

def get_mac()
    #- Prefer the Wi-Fi MAC even when offline; Ethernet may not be compiled in. -#
    var mac = tasmota.wifi(MAC)
    if mac && mac != constants.MAC_EMPTY
        return mac
    end
    mac = tasmota.eth(MAC)
    if mac && mac != constants.MAC_EMPTY
        return mac
    end
    raise "Couldn't get MAC address"
end

def get_mac_short()
    return string.replace(string.tolower(get_mac()), ':', '')
end

def get_mac_last_six()
    return string.toupper(get_mac_short()[-6..])
end

var mod = module('tools_network')
mod.get_mac = get_mac
mod.get_mac_short = get_mac_short
mod.get_mac_last_six = get_mac_last_six
return mod
