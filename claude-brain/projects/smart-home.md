# Smart home: bedroom

Home Assistant on the Mac mini as the single brain. Control via Siri on the HomePod mini 2 (through HomeKit Bridge), the Apple Home app, and a Claude agent inside HA (from the iPhone). Claude Code (via MCP) sets up, tests and troubleshoots.

## Status

- 15/12/2026: Plan and prompt drafted (PROMPT.md in github.com/bryanashvyn/smarthome). No phase started. Nothing installed yet.
- 15/12/2026: Research done from a cloud session (RESEARCH.md). Prompt updated: phases reordered, MCP moved to phase 3, aircon and Govee fallbacks changed.
- 15/12/2026: Added phase 7 (Claude agent in HA) and fixed four problems found in a review of the plan (see Decisions).
- 15/12/2026: Added CLAUDE.md, scripts/doctor.sh, tests/smoke-test.md and ha/packages/bedroom.yaml to the repo. doctor.sh tested only with stand-in commands on Linux, not on the Mac.

## Phases

- [ ] 1 Base: UTM, HAOS VM, autostart, FileVault, DHCP reservations **(you)**, onboarding **(you)**, automatic backups to the Mac **(you)**, doctor.sh passes
- [ ] 2 Remote access: Tailscale on Mac and HA, HTTPS via Serve, iPhone test on mobile data **(you)**
- [ ] 3 Claude Code MCP: "Claude Code" HA user **(you)**, OAuth login **(you)**, skill installed
- [ ] 4 Devices: a) Tuya switch and two plugs (Donut Lamp, LED Sign), b) aircon, c) Govee, d) Samsung TV; smoke test each
- [ ] 5 Apple Home: entity IDs frozen, Bridge A and B pairing **(you)**, full smoke test with Siri **(you)**
- [ ] 6 Automations: scene contents **(you)**, scripts and scenes, offline alert, Tuya trial reminder, repo YAML matches HA
- [ ] 7 Claude agent: Anthropic key and spend limit **(you)**, integration, "Claude" assistant, iPhone Assist set up **(you)**, agent smoke test **(you)**

## Decisions so far

- 15/12/2026: HA Core minimum 2026.12.2 (2026.12.1 had a security issue fixed in the 2026.12.2 hotfix). HAOS has its own version numbers, so use the latest stable HAOS.
- 15/12/2026: FileVault off, automatic login on, so the VM comes back after power cuts and macOS update restarts. Trade-off accepted: anyone with physical access to the Mac can get into it. Needs Bryan's confirmation at phase 1 before changing it.
- 15/12/2026: Presence for Coming Home / Leaving: Home Assistant Companion app on Bryan's iPhone.
- 15/12/2026: Apple Home scenes: native Home scenes ("Movie Mode", "Coming Home", "Leaving", "Bedtime"), each turning on an HA script exposed as a switch named "<Name> (HA)". HomeKit Bridge cannot create native scenes itself.
- 15/12/2026: Scene contents (Movie Mode, Bedtime, Coming Home temperature): to be decided by Bryan at phase 6.
- 15/12/2026: TV goes on a second HomeKit Bridge in accessory mode (HomeKit requires this for TVs).
- 15/12/2026: Rooms are set in the Home app while pairing. HomeKit Bridge does not pass rooms.
- 15/12/2026: Lamp plug converted to a light (switch_as_x) so Siri treats it as a light.
- 15/12/2026: IKEA Varmblixt lamp is named "Donut Lamp" (Bryan's choice). Avoids a Siri clash between "Lamp" and "Floor Lamp".
- 15/12/2026: MCP: official mcp_server, Device control URL only (/api/mcp/assist), so Claude Code sees only entities exposed to voice assistants. OAuth login (`claude mcp login`), no access token. ha-mcp not used (full admin).
- 15/12/2026: Claude Code needs HTTPS for MCP, so HA gets an HTTPS address via Tailscale Serve (phase 2) before MCP (phase 3).
- 15/12/2026: Phase order: 1 Base, 2 Remote access (HTTPS), 3 Claude Code MCP, 4 Devices, 5 Apple Home, 6 Automations and scenes. MCP moved before devices so each device is checked via MCP as it's added.
- 15/12/2026: Claude Code gets no admin access to HA. It walks Bryan through the UI and gives YAML to paste.
- 15/12/2026: HAOS: generic-aarch64 latest stable (18.4 on 15/12/2026), checked against SHA256SUMS. UTM: Emulate (QEMU), 4 GB RAM, 2 cores, VirtIO, disk resized to 64G, Bridged (Advanced). Autostart via UTM Shortcut in Login Items.
- 15/12/2026: Aircon: EnzoD86/tuya-smart-ir-ac is the main route (official Tuya expected to give no IR aircon control). localtuya_rcULTRA dropped: it only creates a raw remote entity, no climate. Risk: Tuya IoT Core trial must be renewed; log expiry.
- 15/12/2026: Govee fallbacks: govee2mqtt first (needs Mosquitto add-on), hacs-govee second. TV fallback: ha-samsungtv-smart.
- 15/12/2026: Govee models: Floor Lamp Basic H6076 (on govee_light_local's list, full local control) and DreamView T1 H6199 (not on the list; likely needs govee2mqtt with a Govee API key). Model codes from Govee's own pages, to confirm in the Govee app.
- 15/12/2026: DreamView sync (floor lamp follows the TV) stays in the Govee app. HA starts it through a Govee Tap-to-Run exposed by govee2mqtt (needs Govee login in the add-on, unofficial IoT API). Movie Mode must not set the Govee lights' colour or brightness. Not yet tested: whether a Tap-to-Run can start DreamView.
- 15/12/2026: LED sign above the bed goes on a second Tuya plug, on/off only; its own dimmer stays at a fixed level.
- 15/12/2026: Soundbar controlled only through the TV over HDMI ARC. No separate integration.
- 15/12/2026: Fixed IPs via router DHCP reservations. Bryan doesn't know how yet; Claude to guide at phase 1, Bryan makes the change.
- 15/12/2026: HA backup at the end of every phase.
- 15/12/2026: Reviewed Homebridge, Zigbee2MQTT, ESPHome, Frigate, echo-dot-assist, OpenJarvis, Jarvis, ha-mcp. None installed (see RESEARCH.md). ESPHome kept as a later option for local aircon control.
- 15/12/2026: Claude agent inside HA (official Anthropic integration), talked to from the iPhone (Companion app Assist, on-device speech). Model: the current Haiku, Device control tools only, "Prefer handling commands locally" on, USD 5 monthly spend limit. Siri on the HomePod unchanged; no Siri Shortcuts. Instructions kept in ha/agent/instructions.md. Phase 7.
- 15/12/2026: echo-dot-assist can't be adapted to the HomePod (Echo-only exploit). Not used.
- 15/12/2026: "Claude Code" HA user is not local-only: HA treats Tailscale addresses as remote, so local-only would block its login.
- 15/12/2026: Reverse-proxy settings go in the HA UI (HTTP server), not configuration.yaml (HA 2026.8 change). HA LAN URL is likely port 80, not 8123.
- 15/12/2026: Automatic daily HA backups, keep 7, to the VM and a shared folder on the Mac. Emergency kit (encryption key) in Bryan's password manager. Phase 1.
- 15/12/2026: Borrowed habits from those repos instead of installing them: CLAUDE.md standing rules; a separate non-admin "Claude Code" HA user for MCP; read tools auto-allowed, write tools ask; backup plus Check configuration before every HA change; all HA YAML kept first in ha/packages/bedroom.yaml with `!secret` for secrets; entity IDs frozen before HomeKit pairing; scripts/doctor.sh health check; tests/smoke-test.md per device; device-offline alert in phase 6; home-assistant-best-practices skill. ESPHome IR (Toshiba supported) is Plan B for the aircon.

## Devices

| Device | Brand / model | Integration | Entity IDs | MAC / IP | Status |
|---|---|---|---|---|---|
| Light switch, 3 gangs | Movee (Tuya-based, unverified) | tuya | | | Moving to Smart Life |
| IR blaster + aircon | Tuya IR hub, Toshiba aircon | tuya-smart-ir-ac (official tuya checked first) | | | Moving to Smart Life |
| Donut Lamp | Tuya Wi-Fi plug + IKEA Varmblixt | tuya + switch_as_x | | | Arriving |
| LED Sign (name TBC) | Tuya Wi-Fi plug (to buy) + older non-smart LED sign with its own dimmer | tuya + switch_as_x (on/off only) | | | Plug to buy |
| Floor Lamp | Govee Floor Lamp Basic H6076, hardware 3.01.01 | govee_light_local (supported, full control) | | | |
| TV Light | Govee DreamView T1 H6199, hardware 3.02.01 | govee2mqtt via Govee cloud API, likely (not on govee_light_local list; LAN Control probably absent) | | | |
| TV | Samsung Crystal UHD UE100F 55" (2025) | samsungtv (fallback: ha-samsungtv-smart) | | | |
| Soundbar | Creative Stage Pro (HDMI ARC) | via TV | n/a | n/a | Arriving |
| Home hub | HomePod mini 2 | Apple Home | n/a | | |

## Versions

| Component | Version | Date |
|---|---|---|

## Backups

| Name | After phase | Date |
|---|---|---|

## Open items

- Names for the three switch gangs (phase 4).
- Name for the LED sign before pairing (phase 5). Working name "LED Sign".
- DreamView T1: check the Govee app for a LAN Control switch (phase 4c).
- Router model and DHCP reservation steps (phase 1).
- Scene contents (phase 6).
- Tuya IoT Core trial expiry date, if EnzoD86 is used (phase 4b). Phase 6 adds a reminder 14 days before.

## Ideas (not approved, ask Bryan first)

- TV Light turns on and off with the TV.
- Bedtime aircon steps up 1 to 2 °C a few hours after Bedtime, so it isn't too cold by morning and uses less power.
- If HA itself goes down, nothing inside HA can warn Bryan. A check from outside (e.g. the Mac running doctor.sh on a schedule) would need a way to notify the iPhone; not designed yet.
