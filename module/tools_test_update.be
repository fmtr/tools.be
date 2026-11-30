import tools

var testing = tools.testing

def tools_test_update_tag_preserves_prerelease_text()
    var version = testing.with_stub(tools.web, "resolve_redirects", /url -> "https://example.invalid/tag/V3.1-dev", def()
        return tools.update.get_latest_version_github("owner", "project")
    end)
    assert(testing.assert_equal(version, "3.1-dev", "only the leading version marker is removed"))
end

testing.parametrize('tools_test_update_asset_destination', [
    {'name': 'implicit_prefix', 'values': ['3.2-dev', 'v3.2-dev']},
    {'name': 'explicit_prefix', 'values': ['V3.2-dev', 'V3.2-dev']},
    {'name': 'latest_exact_tag', 'values': [nil, 'release-preview']},
], def(version, tag)
    var spy = testing.Spy().stub('download', false)
    testing.with_stub(tools.web, 'resolve_redirects', /url->'https://example.invalid/tag/release-preview', def()
        return testing.with_stub(tools.web, 'download_url', spy.callback('download'), def()
            return tools.update.update_tapp_github_asset(version, 'acorn', 'sprout', 'leaf.tapp', nil)
        end)
    end)
    spy.assert_called('download', [f'https://github.com/acorn/sprout/releases/download/{tag}/leaf.tapp', '/leaf.tapp', nil], 1)
end)

def tools_test_update_stubs_failed_download_without_restarting()
    var download_spy = testing.Spy()
    download_spy.stub("download_url", false)
    var url = "https://example.invalid/archive"
    var destination = "/sample.tapp"

    var result = testing.with_stub(tools.web, "download_url", download_spy.callback("download_url"), def()
        return tools.update.update_tapp_github_asset(url, "sample-org", "sample-project", "sample.tapp", destination)
    end)

    assert(testing.assert_false(result, "download failure result"))
    assert(download_spy.assert_called("download_url", [url, destination, nil], 1))
end
