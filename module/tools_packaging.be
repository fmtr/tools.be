import re
import string

var ARCHIVE = '(/([a-zA-Z0-9_,.-]+)(\\[([a-zA-Z_,-]+)?\\])?\\.[Tt][Aa][Pp][Pp])#'

def get_metadata(path)
    #- Extract the archive component, not the script name following the # separator. -#
    var matches = re.searchall(ARCHIVE, path)
    if !size(matches)
        return {'path': nil, 'module': nil, 'extras': nil}
    end
    var match = matches[0]
    var extras = nil
    if match[3] != nil
        extras = match[4] ? string.split(match[4], ',') : []
    end
    return {'path': match[1], 'module': match[2], 'extras': extras}
end

var mod = module('tools_packaging')
mod.get_metadata = get_metadata
return mod
