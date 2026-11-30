# `tools.network`

`get_mac()` reads `tasmota.wifi('mac')` and falls back to `tasmota.eth('mac')` if the Wi-Fi address is absent or all zeroes. It raises if neither interface supplies an address. No `Status` command or broker connection is needed.

`get_mac_short()` returns all twelve hex digits in lowercase without separators. `get_mac_last_six()` returns the final six digits in uppercase, suitable for a `%06X` MQTT topic.
