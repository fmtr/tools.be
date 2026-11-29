# `tools.network`

These functions query Tasmota's `Status 5` response for the device's Wi-Fi and Ethernet MAC addresses:

- `get_mac()` prefers the Wi-Fi MAC when it is present and nonzero; otherwise it returns the Ethernet MAC. It raises if neither interface has a usable address.
- `get_mac_short()` returns the selected MAC in lowercase hexadecimal without colon separators.
- `get_mac_last_six()` returns the last three octets as lowercase hexadecimal without separators. This is used to expand Tasmota's `%06X` topic pattern.

```berry
import tools
print(tools.network.get_mac())
print(tools.network.get_mac_last_six())
```

These helpers reflect the device's current status response; they do not accept a MAC address as an argument.
