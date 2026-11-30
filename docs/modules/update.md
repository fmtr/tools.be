# `tools.update`

`update_tapp(name, url, path)` downloads a TAPP and issues `Restart 1` **only on success**. This restarts the whole device, not just the Berry VM. A successful transfer does not validate the TAPP's contents.

`update_tapp_github_asset(url_or_version, org, repo, asset_filename, path)` defaults the destination to `/<asset_filename>`:

- Pass an HTTP(S) URL to download directly.
- Pass a version to fetch a release asset. `1.2` selects tag `v1.2`; an explicit `v` or `V` prefix is preserved.
- Pass `nil` to use the exact tag returned by the latest-release redirect, even if it has no `v` prefix.

`get_latest_release_tag_github(org, repo)` returns that tag unchanged. `get_latest_version_github(org, repo)` removes only a leading `v` or `V`, preserving prerelease text such as `-dev`.

See [web helpers](web.md) for transfer behavior and [Quick start](../quick-start.md) for installation.
