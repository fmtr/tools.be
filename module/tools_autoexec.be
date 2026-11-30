import string

class Command
    #- Tokens used by the console entry point and its resume command. -#
    static var NAME = 'tools'
    static var TEST = 'test'
    static var MODULES = '--modules'
end

def tools_command(cmd, idx, payload, payload_json)
    #- Delay importing the runner until a valid test request arrives. -#
    var args = string.split(payload, ' ')
    var modules, run_id
    if args[0] != Command.TEST || size(args) > 3
        tasmota.resp_cmnd_str('Usage: tools test [run_id] | tools test --modules module1,module2')
        return
    end
    if size(args) == 3
        if args[1] != Command.MODULES
            tasmota.resp_cmnd_error()
            return
        end
        modules = string.split(args[2], ',')
    elif size(args) == 2
        run_id = args[1]
    end
    import tools_testing
    run_id = tools_testing.Runner.run(Command.NAME, modules, run_id)
    tasmota.resp_cmnd_str(run_id)
end

def autoexec(metadata)
    #- Loose-file development keeps the configured serial level active past boot. -#
    if !metadata['path'] || metadata['channel_id'] == 'development'
        var level = tasmota.settings.seriallog_level
        if level > 0
            tasmota.cmd(f'SerialLog {level}')
        end
    end
    tasmota.add_cmd(Command.NAME, tools_command)
    import tools_logger
    var version = metadata['version']
    tools_logger.logger.info(f'Loaded tools {version}; use `import tools` or `tools test`.')
end

var mod = module('tools_autoexec')
mod.Command = Command
mod.autoexec = autoexec
mod.command = tools_command
return mod
