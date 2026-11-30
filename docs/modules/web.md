# `tools.web`

`resolve_path(url, file_path)` preserves an explicit destination. Otherwise it takes the URL's last path component, ignoring query and fragment. An origin with no path or a path ending in `/` selects `index.html`.

- `read_url(url, retries)` returns the body of HTTP 200 (including an empty string), or `false` on failure. Default: no retries.
- `download_url(url, file_path, retries)` follows redirects and checks the stream write result and, when known, content length. It returns a boolean. It writes to the destination directly; a failed transfer may leave a partial file.
- `resolve_redirects(url)` probes one hop without following it. It returns `Location` for 301, 302, 303, 307 or 308, or the original URL for 200. Other statuses or a missing Location raise `connection_error`.

`Downloader(url, path, cb_success, cb_failure, tries)` makes the first transfer synchronously, then schedules failed attempts on its own timer, two seconds apart. `close()` cancels a pending retry without invoking either callback. For both download APIs the default is ten retries **after** the first attempt; zero means exactly one attempt. Each attempt closes its client before reporting the result. Prefer `Downloader` when immediate repeated HTTP requests would block the device loop.

`HttpRequest` owns the lifetime of a single GET. Subclasses can override `new_client()` to supply another webclient-compatible transport. See also [update helpers](update.md).
