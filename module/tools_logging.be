import string
import tools_constants as constants

class Logger
    #- Apply the caller's verbosity ceiling before either output sink formats a message. -#
    static var NONE = 0
    static var ERROR = 1
    static var INFO = 2
    static var DEBUG = 3
    static var DEBUG_MORE = 4
    static var LEVEL_NAMES = ['NONE', 'ERROR', 'INFO', 'DEBUG', 'DEBUG_MORE']

    var prefix, level, log_repl

    static def get_level_name(level)
        return Logger.LEVEL_NAMES[level]
    end

    def init(prefix, level, log_repl)
        self.prefix = string.toupper(prefix ? prefix : constants.NAME_SHORT)
        self.level = level == nil ? self.DEBUG_MORE : level
        self.log_repl = log_repl == nil ? true : log_repl
    end

    def none(messages, log_repl)
    end

    def error(messages, log_repl)
        self.log(messages, self.ERROR, log_repl)
    end

    def info(messages, log_repl)
        self.log(messages, self.INFO, log_repl)
    end

    def debug(messages, log_repl)
        self.log(messages, self.DEBUG, log_repl)
    end

    def debug_more(messages, log_repl)
        self.log(messages, self.DEBUG_MORE, log_repl)
    end

    def log(messages, level, log_repl)
        if level == self.NONE || level > self.level
            return
        end
        var text = isinstance(messages, list) ? messages.concat(' ') : str(messages)
        var mirror = log_repl == nil ? self.log_repl : log_repl
        self.emit(f'{self.prefix}: {text}', level, mirror)
    end

    def emit(text, level, mirror)
        #- The optional console sink is the only place that needs a raw print. -#
        log(text, level)
        if mirror
            var timestamp = tasmota.time_str(tasmota.rtc_utc())
            print(f'{timestamp}: [{self.get_level_name(level)}] {text}')
        end
    end
end

var mod = module('tools_logging')
mod.Logger = Logger
return mod
