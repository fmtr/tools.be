import string
import tools_logger

var logger = tools_logger.logger
var DEFAULT_RETRIES = 10

class Http
    #- Protocol values shared by redirect probes and ordinary GETs. -#
    static var OK = 200
    static var REDIRECTS = [301, 302, 303, 307, 308]
    static var LOCATION = 'Location'
    static var ERROR = 'connection_error'
end

def resolve_path(url, file_path)
    #- Infer a filename from the path, never from the authority, query or fragment. -#
    if file_path != nil
        return file_path
    end
    var clean = string.split(string.split(url, '?', 1)[0], '#', 1)[0]
    var parts = string.split(clean, '/')
    if size(parts) == 3 && string.find(clean, '://') >= 0
        return 'index.html'
    end
    var name = parts.pop()
    return size(name) ? name : 'index.html'
end

class HttpRequest
    #- Close a fresh client after every GET, including failed response handling. -#
    var url

    def init(url)
        self.url = url
    end

    def new_client()
        return webclient()
    end

    def get(follow, consume)
        var client = self.new_client()
        var result
        try
            client.set_follow_redirects(follow)
            if !follow
                client.collect_headers(Http.LOCATION)
            end
            client.begin(self.url)
            var status = client.GET()
            if follow && status != Http.OK
                raise Http.ERROR, f'HTTP {status}'
            end
            result = consume(client, status)
        except .. as error, message
            client.close()
            raise error, message
        end
        client.close()
        return result
    end

    def save(destination)
        #- urlfetch returns HTTP status on current firmware, not write_file's byte count. -#
        return self.get(true, def(client, status)
            var expected = client.get_size()
            var written = client.write_file(destination)
            if written < 0 || (expected >= 0 && written != expected)
                raise 'io_error', f'Wrote {written} bytes to {destination}; expected {expected}'
            end
            return true
        end)
    end

    def retry(retries, operation)
        #- Always try once. Only transport and write failures consume the retry budget. -#
        while true
            try
                return operation()
            except 'connection_error', 'io_error', 'value_error' as error, message
                logger.error(f'GET {self.url}: {error}: {message}')
            end
            if retries <= 0
                return false
            end
            retries -= 1
        end
    end

    def redirect()
        return self.get(false, def(client, status)
            if status == Http.OK
                return self.url
            end
            if Http.REDIRECTS.find(status) != nil
                var location = client.get_header(Http.LOCATION)
                if location
                    return location
                end
            end
            raise Http.ERROR, f'No redirect location for HTTP {status}'
        end)
    end
end

def read_url(url, retries)
    var request = HttpRequest(url)
    return request.retry(retries == nil ? 0 : retries, /->request.get(true, /client status->client.get_string()))
end

def download_url(url, file_path, retries)
    var request = HttpRequest(url)
    var destination = resolve_path(url, file_path)
    return request.retry(retries == nil ? DEFAULT_RETRIES : retries, /->request.save(destination))
end

def resolve_redirects(url)
    return HttpRequest(url).redirect()
end

class Downloader: HttpRequest
    #- Retry on the device timer queue without sharing a timer with another transfer. -#
    static var delay = 2
    var path, rule_id, cb_success, cb_failure

    def init(url, path, cb_success, cb_failure, tries)
        import uuid
        super(self).init(url)
        self.path = resolve_path(url, path)
        self.rule_id = uuid.uuid4()
        self.cb_success = cb_success
        self.cb_failure = cb_failure
        self.download(tries == nil ? DEFAULT_RETRIES : tries)
    end

    def download(tries)
        if self.retry(0, /->self.save(self.path))
            logger.info(f'Downloaded {self.url} to {self.path}')
            if self.cb_success != nil
                self.cb_success()
            end
        elif tries > 0
            tasmota.set_timer(self.delay * 1000, /->self.download(tries - 1), self.rule_id)
        elif self.cb_failure != nil
            self.cb_failure()
        end
    end

    def close()
        tasmota.remove_timer(self.rule_id)
    end
end

var mod = module('tools_web')
mod.HttpRequest = HttpRequest
mod.resolve_path = resolve_path
mod.read_url = read_url
mod.download_url = download_url
mod.resolve_redirects = resolve_redirects
mod.Downloader = Downloader
return mod
