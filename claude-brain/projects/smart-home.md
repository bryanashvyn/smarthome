# Smart home: bedroom

Home Assistant on the Mac mini as the single brain. Control via Siri on the HomePod mini 2 (through HomeKit Bridge), the Apple Home app, and Claude Code (via MCP).

## Status

- 15/12/2026: Plan and prompt drafted (PROMPT.md in github.com/bryanashvyn/smarthome). No phase started. Nothing installed yet.

## Decisions so far

- 15/12/2026: HA Core minimum 2026.12.2 (2026.12.1 had a security issue fixed in the 2026.12.2 hotfix). HAOS has its own version numbers, so use the latest stable HAOS.
- 15/12/2026: FileVault off, automatic login on, so the VM comes back after power cuts and macOS update restarts. Trade-off accepted: anyone with physical access to the Mac can get into it. Needs Bryan's confirmation at phase 1 before changing it.
- 15/12/2026: Presence for Coming Home / Leaving: Home Assistant Companion app on Bryan's iPhone.
- 15/12/2026: Apple Home scenes: native Home scenes ("Movie Mode", "Coming Home", "Leaving", "Bedtime"), each turning on an HA script exposed as a switch named "<Name> (HA)". HomeKit Bridge cannot create native scenes itself.
- 15/12/2026: Scene contents (Movie Mode, Bedtime, Coming Home temperature): to be decided by Bryan at phase 6.
- 15/12/2026: TV goes on a second HomeKit Bridge in accessory mode (HomeKit requires this for TVs).
- 15/12/2026: Rooms are set in the Home app while pairing. HomeKit Bridge does not pass rooms.
- 15/12/2026: Lamp plug converted to a light (switch_as_x) so Siri treats it as a light.
- 15/12/2026: MCP: official mcp_server, scoped with the Assist "Expose" settings. ha-mcp not used (it can do far more than this needs).
- 15/12/2026: Soundbar controlled only through the TV over HDMI ARC. No separate integration.
- 15/12/2026: Fixed IPs via router DHCP reservations. Bryan doesn't know how yet; Claude to guide at phase 1, Bryan makes the change.
- 15/12/2026: HA backup at the end of every phase.

## Devices

| Device | Brand / model | Integration | Entity IDs | MAC / IP | Status |
|---|---|---|---|---|---|
| Light switch, 3 gangs | Movee (Tuya-based) | tuya | | | Moving to Smart Life |
| IR blaster + aircon | Tuya IR hub, Toshiba aircon | tuya (fallback: tuya-smart-ir-ac / localtuya_rcULTRA) | | | Moving to Smart Life |
| Lamp plug | Tuya Wi-Fi plug + IKEA Varmblixt | tuya + switch_as_x | | | Arriving |
| Floor Lamp | Govee (model TBC) | govee_light_local (fallback: hacs-govee) | | | |
| TV Light | Govee TV LED strip (model TBC) | govee_light_local (fallback: hacs-govee) | | | |
| TV | Samsung Crystal UHD UE100F 55" (2025) | samsungtv | | | |
| Soundbar | Creative Stage Pro (HDMI ARC) | via TV | n/a | n/a | Arriving |
| Home hub | HomePod mini 2 | Apple Home | n/a | | |

## Versions

| Component | Version | Date |
|---|---|---|

## Backups

| Name | After phase | Date |
|---|---|---|

## Open items

- Names for the three switch gangs (phase 3).
- Govee models, to confirm LAN control support (phase 3).
- Router model and DHCP reservation steps (phase 1).
- Scene contents (phase 6).
