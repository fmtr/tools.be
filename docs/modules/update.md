# `tools.update`

Update helpers download a TAPP and restart the entire Tasmota device after a successful download. They do not just restart the Berry VM.

## Functions

- `update_tapp(name, url, path)` calls `tools.web.download_url()` for `url` and `path`; when that helper returns true it issues `Restart 1`, then returns true. It returns false without restarting when the helper returns false. Because `tools.web.download_url()` currently ignores `tasmota.urlfetch()`'s negative byte-count result, this path can treat a failed fetch as successful if it did not raise; verify the TAPP download result before relying on this helper.
- `get_latest_release_tag_github(org, repo)` follows GitHub's latest-release redirect and returns the final URL component (the tag).
- `get_latest_version_github(org, repo)` returns the tag after removing lowercase `v` characters.
- `update_tapp_github_asset(url_or_version, org, repo, asset_filename, path)` downloads a direct HTTP URL when `url_or_version` starts with `http`. Otherwise it uses the provided version, or resolves the latest version when it is `nil`, and constructs the GitHub release-asset URL. For version-based downloads, the default destination is `/<asset_filename>`.

GitHub latest-release lookup depends on the running firmware's `webclient` redirect support. Check `tools.constants.WEB_CLIENT_SUPPORTS_REDIRECTS` on the target. Download success means the file was fetched; it does not validate that the TAPP will start successfully.

```berry
import tools
var current_firmware_can_follow = tools.constants.WEB_CLIENT_SUPPORTS_REDIRECTS
```

Use these functions only when an immediate device restart after a successful download is intended. For the download-and-restart installation flow from the TAPP link, see [Quick start](../quick-start.md).
