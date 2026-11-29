# `tools.web`

This module provides HTTP helpers built on Tasmota's `webclient` and `tasmota.urlfetch()` APIs.

## Functions and classes

- `resolve_path(url, file_path)` returns an explicit `file_path` unchanged. If it is `nil`, it selects the URL's final path component; a URL ending in `/` maps to `index.html`.
- `read_url(url, retries)` returns the response body for HTTP 200. For other status codes it logs an error and returns false. The current implementation makes one GET; `retries` is accepted but unused.
- `download_url(url, file_path, retries)` uses `tasmota.urlfetch()` and returns true if the call completes without raising; it catches exceptions and retries recursively. `retries` defaults to 10 retries after the initial attempt (up to 11 attempts total) before returning false. The current wrapper ignores `urlfetch()`'s byte-count return, so a negative failure result that does not raise can be reported as true.
- `resolve_redirects(url)` returns the Location for HTTP 301 or 302 and the original URL for HTTP 200. It raises if the firmware lacks `webclient.set_follow_redirects` or returns another status.
- `Downloader(url, path, cb_success, cb_failure, tries)` performs an HTTP GET asynchronously and writes the response to a file. It calls the success callback on status 200 or failure callback when attempts are exhausted.

`Downloader` schedules retries through a Tasmota timer with a shared timer ID, so do not run concurrent downloader instances. Pass `tries` explicitly; although the constructor stores 10 when it is omitted, the initial download call currently receives the original argument.

`download_url()` only downloads a file; it does not activate a TAPP. See [Quick start](../quick-start.md) for the TAPP download-and-restart command.
