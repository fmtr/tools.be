# `tools.constants`

This module centralizes package identity and Tasmota-related constants:

| Member | Meaning |
| --- | --- |
| `VERSION` | Version read from TAPP metadata. |
| `IS_DEVELOPMENT` | True when `VERSION` contains `development`. |
| `NAME` / `NAME_SHORT` | Package name (`tools`) and short logging prefix (`t.b`). |
| `MAC_EMPTY` | All-zero MAC address sentinel. |
| `ON` / `OFF` | Tasmota string values. |
| `WEB_CLIENT_SUPPORTS_REDIRECTS` | Whether the current firmware's `webclient` exposes `set_follow_redirects`. |

The redirect capability is detected from the runtime API at module import time. Use it before calling redirect-dependent functionality such as `tools.web.resolve_redirects()`; that function raises when redirect support is absent.
