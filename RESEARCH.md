# Research notes (15/12/2026)

Checked from a cloud session, without access to the Mac or the devices. Repo numbers are as of 15/12/2026.

## Findings that changed the plan

1. **Claude Code needs HTTPS for MCP.** HA's MCP docs say Claude Code connects to MCP servers over HTTPS only. A plain `http://homeassistant.local:8123` won't work. Tailscale Serve gives HA an HTTPS `*.ts.net` address, so Tailscale now has to come before the MCP phase. Source: https://www.home-assistant.io/integrations/mcp_server/
2. **No access token needed.** HA's MCP server supports OAuth. The flow is `claude mcp add --transport http home-assistant <url>`, then `claude mcp login home-assistant`, then log in to HA in the browser. This fits the "no secrets in chat" rule better than a long-lived token.
3. **Scope MCP with the Device control URL.** `/api/mcp/assist` only sees entities exposed to voice assistants. The main URL `/api/mcp` exposes every tool set by default, including the admin "Home Assistant" set, which can change integrations and run any action. So use `/api/mcp/assist`.
4. **MCP moved earlier (now phase 3).** That way Claude Code can check each device itself as it's added, which the "done" criteria need.
5. **localtuya_rcULTRA dropped.** It's a fork of ClusterM/localtuya_rc with one commit (22/03/2026), 0 stars and issues turned off. Both versions only create a raw `remote` entity, which you drive with learned IR codes. Neither gives a climate (aircon) entity, so neither can meet "temperature, mode, fan". If raw local IR is ever needed, use the upstream ClusterM/localtuya_rc.
6. **Aircon: EnzoD86/tuya-smart-ir-ac is the realistic route.** The official Tuya integration supports every platform except lock and remote, and IR universal remotes have been reported as unsupported (home-assistant/core issue #120598). EnzoD86 creates a proper climate entity through the Tuya cloud's IR aircon API, using the Toshiba remote you set up in Smart Life. It needs:
   - a Tuya IoT cloud project with IoT Core and IR Control Hub Open Services authorised
   - the data centre matching your Smart Life account
   - your Smart Life account linked to the project
   - the Device IDs of the hub and the aircon remote

   The Access ID and Secret go into HA's own setup form. Risk: IoT Core is a trial that has to be renewed periodically, so the aircon stops working if it lapses. Log the expiry date.
7. **HAOS version.** The latest generic-aarch64 HAOS is 18.4 (27/10/2026). 18.5 is a Raspberry Pi-only security release. Releases now ship `SHA256SUMS` plus a sigstore bundle, so the image can be verified. HA Core 2026.12.2 is a security hotfix for 2026.12.1.
8. **UTM specifics** (from iXanadu/haos-on-mac Phase 1):
   - Use Emulate (QEMU), not Virtualize. HAOS won't boot on Apple Virtualization.
   - 4 GB RAM, 2 cores, VirtIO disk.
   - Resize the disk to 64G with `qemu-img` before first boot. The default 6 GB fills up fast.
   - Network: Bridged (Advanced).

   That repo's other phases (Ollama, voice, memory, music) aren't part of this project. The repo doesn't cover autostart or power settings.
9. **VM autostart.** UTM's docs: create a Shortcut with UTM's "Start Virtual Machine" action, then add it to Login Items. Headless mode is optional. Source: https://docs.getutm.app/advanced/remote-control/
10. **Govee local support is per model.** govee_light_local has a fixed list of supported model numbers. Models not on the list only get on/off (no brightness or colour). Check both models before choosing between local and a fallback. List: https://www.home-assistant.io/integrations/govee_light_local/
11. **Tuya multi-gang switches** show up as child devices "Channel 1/2/3". Rename each one in HA.
12. **Soundbar.** Creative documents a TV ARC setup for the Stage Pro (support.creative.com KB 201219). Samsung's name for HDMI-CEC is Anynet+.
13. **HA now has native infrared support** (2026.4: the `infrared` entity platform, with ESPHome IR proxies). A local aircon setup could one day use an ESPHome IR blaster instead of the Tuya cloud. Not useful today: it needs new hardware, and I found no Toshiba integration for it yet.

## GitHub repos

| Repo | Stars | Last push | Use here | Verdict |
|---|---|---|---|---|
| iXanadu/haos-on-mac | 14 | 20/07/2026 | HAOS VM in UTM | Use Phase 1 only |
| EnzoD86/tuya-smart-ir-ac | 145 | 05/12/2026 | Aircon climate via Tuya cloud | Main aircon route |
| iwanstudio/localtuya_rcULTRA | 0 | 22/03/2026 | Local IR remote (no climate) | Drop |
| ClusterM/localtuya_rc | 124 | 22/11/2026 | Upstream of the above | Only if raw local IR is ever needed |
| azerty9971/xtend_tuya | 380 | 08/12/2026 | Adds Tuya features the official integration lacks, incl. IR hub learned keys | Backup if EnzoD86 fails; also needs a Tuya IoT project |
| make-all/tuya-local | 3,871 | 14/12/2026 | Local (no cloud) control of Tuya switches and plugs | Optional later, to drop cloud dependence for the switch and plug |
| wez/govee2mqtt | 1,532 | 15/06/2026 | Govee via LAN and cloud, through MQTT | First Govee fallback (needs the Mosquitto add-on) |
| LaggAt/hacs-govee | 368 | 28/04/2026 | Govee via cloud API | Second Govee fallback (183 open issues) |
| ollo69/ha-samsungtv-smart | 690 | 26/05/2026 | Samsung TV with SmartThings API | Fallback if power-on or state is unreliable |
| homeassistant-ai/ha-mcp | 8,442 | 15/12/2026 | Full-admin MCP for HA | Not used: it can change anything, against "expose only" |
| litinoveweedle/SmartIR | 243 | 24/01/2025 | IR climate via Broadlink/ESPHome etc. | No Tuya support; not used |

## Not verified

- Movee is Tuya-based. If the switch works in Smart Life, the official Tuya integration will see it.
- That the official Tuya integration gives no aircon control for your specific hub. Phase 4b checks this first.
- Which Tuya data centre a Singapore Smart Life account maps to. Use Tuya's mapping guide during setup.
- The exact Samsung menu name for network power-on on the 2025 UE100F.
- Your Govee model numbers against the supported list.

## Other repos considered (15/12/2026)

None of these are added to the plan. Customising Home Assistant means configuration, integrations and YAML, not editing its source code: a modified copy of HA stops getting updates and security fixes (for example the 2026.12.2 hotfix).

| Repo | Why not now |
|---|---|
| home-assistant/core | Already the core of the plan. Use it as released, don't fork it. |
| homebridge/homebridge | Does the same job as HA's built-in HomeKit Bridge. Running both would show every device twice in Apple Home. Only worth it if an HA entity won't expose properly. |
| Koenkk/zigbee2mqtt | No Zigbee devices in the setup. Needs a Zigbee USB coordinator, which also has to be passed through to the UTM VM. Only if Zigbee devices are bought later. |
| esphome/esphome | Not needed now. Possible later: an ESP32 IR blaster with HA's native infrared support (2026.4) could control the aircon locally instead of through the Tuya cloud. Needs new hardware and flashing. |
| blakeblackshear/frigate | Camera recorder (NVR). No cameras in the setup. |
| Gamer92000/echo-dot-assist | Replaces an Echo Dot's firmware to make it an HA voice satellite. No Echo in the setup, voice goes through the HomePod, and flashing firmware is a stop-and-ask item. |
| open-jarvis/openjarvis | Research framework for on-device AI agents, not a home-control tool. |
| "Jarvis" (several, e.g. mattmaas/Jarvis-Assistant-for-HASS) | Alternative voice assistants inside HA. Conflicts with "voice goes through HomeKit Bridge only". |
| homeassistant-ai/ha-mcp | Full admin over HA. Not used for daily control. Only option: let Claude Code configure HA itself during setup, then remove it. |

Full READMEs not read for Homebridge, Zigbee2MQTT, ESPHome and Frigate. The table is based on what each project is for, not a code review.
