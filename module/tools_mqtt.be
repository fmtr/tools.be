import string
import tools_network

class Setting
    static var TOPIC = 'Topic'
    static var FULL_TOPIC = 'FullTopic'
    static var TELE_PREFIX = 'Prefix3'
end

def get_topic()
    var topic = tasmota.cmd(Setting.TOPIC)[Setting.TOPIC]
    return string.replace(topic, '%06X', tools_network.get_mac_last_six())
end

def get_topic_lwt()
    #- Respect the configured order of prefix and device topic in FullTopic. -#
    var mask = tasmota.cmd(Setting.FULL_TOPIC)[Setting.FULL_TOPIC]
    var prefix = tasmota.cmd(Setting.TELE_PREFIX)[Setting.TELE_PREFIX]
    var topic = string.replace(string.replace(mask, '%topic%', get_topic()), '%prefix%', prefix)
    while string.endswith(topic, '/')
        topic = topic[0..-2]
    end
    return f'{topic}/LWT'
end

def publish_json(topic, data, retain)
    import mqtt
    import json
    return mqtt.publish(topic, json.dump(data), retain)
end

var mod = module('tools_mqtt')
mod.get_topic = get_topic
mod.get_topic_lwt = get_topic_lwt
mod.publish_json = publish_json
return mod
