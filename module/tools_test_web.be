import tools

var testing = tools.testing

class StubRequest: tools.web.HttpRequest
    var client
    def new_client()
        return self.client
    end
end

testing.parametrize('tools_test_web_transfer', [
    {'name': 'short_write', 'values': [200, 8, 7, 0, false, 1]},
    {'name': 'negative_write', 'values': [200, -1, -1, 1, false, 2]},
    {'name': 'unknown_length', 'values': [200, -1, 8, 3, true, 1]},
    {'name': 'empty_body', 'values': [200, 0, 0, 1, true, 1]},
    {'name': 'bad_status', 'values': [503, 0, 0, 1, false, 2]},
], def(status, length, written, retries, expected, attempts)
    var spy = testing.Spy()
    spy.stub('GET', status).stub('get_size', length).stub('write_file', written)
    var request = StubRequest('https://transfer.invalid')
    request.client = spy
    var result = request.retry(retries, /->request.save('/sample.bin'))
    testing.assert_equal(result, expected, 'transfer outcome')
    testing.assert_equal(spy.count('close'), attempts, 'clients released')
    spy.assert_called('write_file', ['/sample.bin'], status == 200 ? attempts : 0)
end)

testing.parametrize("tools_test_web_resolve_path", [
    {"name": "filename_from_url", "values": ["https://sample.invalid/assets/model.bin", nil, "model.bin"]},
    {"name": "ignore_query_and_fragment", "values": ["https://sample.invalid/a.bin?next=/b#part", nil, "a.bin"]},
    {"name": "origin_without_slash", "values": ["https://sample.invalid", nil, "index.html"]},
    {"name": "root_uses_index", "values": ["https://sample.invalid/", nil, "index.html"]},
    {"name": "explicit_path_preserved", "values": ["https://sample.invalid/assets/model.bin", "/cache/model.bin", "/cache/model.bin"]},
], def(url, requested_path, expected_path)
    assert(testing.assert_equal(tools.web.resolve_path(url, requested_path), expected_path, "resolved download path"))
end)
