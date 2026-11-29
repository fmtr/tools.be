def tools_command(cmd, idx, payload, payload_json)
    var args = string.split(payload, " ")
    if size(args) == 1 && args[0] == "test"
        import tools
        var run_id = tools.testing.Runner.run("tools", nil, nil)
        tasmota.resp_cmnd_str(run_id)
    elif size(args) == 2 && args[0] == "test"
        import tools
        var run_id = tools.testing.Runner.run("tools", nil, args[1])
        tasmota.resp_cmnd_str(run_id)
    elif size(args) == 3 && args[0] == "test" && args[1] == "--modules"
        import tools
        var modules = string.split(args[2], ",")
        var run_id = tools.testing.Runner.run("tools", modules, nil)
        tasmota.resp_cmnd_str(run_id)
    else
        tasmota.resp_cmnd_str("Usage: tools test [run_id] | tools test --modules module1,module2")
    end
end

def autoexec(metadata)
    tasmota.add_cmd("tools", tools_command)
    import tools_version

    var IS_DEVELOPMENT=metadata['channel_id']=='development'

    var message
    if metadata['import']
        message="Successfully imported tools version "+tools_version.VERSION+". You can now access it using the `tools` module, e.g. in `autoexec.be`, Berry Console, etc."
    else
        message="Successfully loaded TAPP and configured paths for tools version "+tools_version.VERSION+". To use it, you will need to `import tools`, e.g. in `autoexec.be`, Berry Console, etc."
    end

    log(message)

    if IS_DEVELOPMENT
        print(message)
    end

end

var mod = module("tools_autoexec")
mod.autoexec=autoexec
mod.command=tools_command
return mod