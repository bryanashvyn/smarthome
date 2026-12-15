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

### Added later on 15/12/2026 (Claude agent and a review of the plan)

14. **A "local access only" HA user can't log in over Tailscale.** HA counts only private, loopback and link-local addresses as local. Tailscale's 100.64.0.0/10 addresses count as remote, and adding them to trusted networks doesn't help (HA issue #184221, open; community thread "Define local network range for 'local access only' users"). Phase 3 now leaves that option off for the "Claude Code" user. The Device control URL already limits it to exposed entities.
15. **Reverse-proxy settings moved to the UI.** Since HA 2026.8 the http settings are under Settings > System > Network > HTTP server, not configuration.yaml. Saving restarts HA and must be confirmed within 5 minutes. Source: https://www.home-assistant.io/integrations/http/
16. **New HAOS installs serve on port 80.** Same page: from 2026.8 the default port on HAOS is 80 (8123 on Container). scripts/doctor.sh now defaults to http://homeassistant.local.
17. **Automatic backups can go to a network share.** Settings > System > Backups > Set up backups gives a daily schedule with retention, encrypted by default. The encryption key is in a downloadable emergency kit, which is needed to restore. Network storage (e.g. a shared folder on the Mac) can be a backup location, so a copy survives if the VM disk dies. Source: https://www.home-assistant.io/common-tasks/general/backups/
18. **Claude as HA's own agent.** The official Anthropic integration adds a Claude conversation agent. With the **Device control** tool set it only sees exposed entities; the **Home Assistant** set needs admin and isn't used. Options include model, thinking level, caching, and web search (extra cost), plus an Instructions field. It needs a paid API key. With **Prefer handling commands locally** on (the default) in the assistant, HA's built-in sentence matching handles known commands first and only passes the rest to Claude. Sources: https://www.home-assistant.io/integrations/anthropic/ and https://www.home-assistant.io/voice_control/
19. **The iPhone can do the speech.** The Companion app's Assist settings have On-device STT and On-device TTS: Apple transcribes on the phone and only text goes to HA. So no speech add-ons are needed on the 2-core VM. Source: https://companion.home-assistant.io/docs/carplay/assist/ (the settings are shared by the app and CarPlay).
20. **The HomePod can't be the agent's microphone.** HA's Apple page covers iPhone, iPad and Mac only (Action button, Control Centre, Lock Screen, back tap). Siri on the HomePod only reaches HA through HomeKit or a custom Shortcut, which this plan excludes. Source: https://www.home-assistant.io/voice_control/apple/
21. **echo-dot-assist can't be adapted to the HomePod.** It only runs on Echo Dot 2, Echo Dot 3 and Echo 2, unlocked through exploits for their MediaTek chips (often with USB or soldering), then replaces Alexa. The HomePod runs Apple's locked, signed software with no public way in.

### Claude agent running cost (estimate)

Prices from https://platform.claude.com/docs/en/about-claude/pricing on 15/12/2026: Claude Haiku 5.5 costs USD 0.10 per million input tokens and USD 0.50 per million output tokens; Claude Sonnet 5.5 costs USD 2 and USD 10.

Assumption, not measured: each request Claude handles sends about 16,000 input tokens (exposed entities, tools and instructions, over about two API calls) and returns about 300.
- Haiku 5.5: about USD 0.002 per request. At 20 requests a day, about USD 1.20 a month.
- Sonnet 5.5: about USD 0.035 per request, about USD 21 a month at the same use.

Requests HA handles locally cost nothing. Phase 7 logs the real figure from the Anthropic Console, and the USD 5 monthly spend limit caps the worst case.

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
- That the DreamView T1 (H6199) has no LAN Control switch. It is missing from govee_light_local's list (checked 15/12/2026), and the visible part of Govee's LAN API list didn't show it, but that list was cut off when read. The Floor Lamp Basic (H6076, also sold as H6076A) is on both lists.

## What we borrowed from other repos (15/12/2026)

None of these repos is installed or forked. Home Assistant is customised through configuration, integrations and YAML; a modified copy of HA stops getting updates and security fixes (for example the 2026.12.2 hotfix). Instead, each repo was read for habits worth copying, and those habits were written into this project.

| Repo | What we took | Where it landed |
|---|---|---|
| home-assistant/core | Packages (one YAML file holding scripts, automations and helpers together) and `!secret` for anything sensitive. | ha/packages/bedroom.yaml, .gitignore |
| homeassistant-ai/ha-mcp (8442 stars) | Give the AI its own account, never yours. Split read tools from write tools. Take a backup and check configuration before every change. Use its companion Agent Skills. The server itself is not used: it needs full admin. | CLAUDE.md "Safety habits"; PROMPT.md phase 3 ("Claude Code" HA user, read tools auto-allowed, write tools ask) |
| homeassistant-ai/skills (1054 stars, pushed 14/12/2026) | The home-assistant-best-practices skill: native triggers over Jinja templates, entity_id not device_id, a deliberate automation mode, safe renaming, "a git copy is not a backup". Installed as a Claude Code plugin, nothing goes into HA. | PROMPT.md approved list and phases 3 and 6; CLAUDE.md |
| Koenkk/zigbee2mqtt | Device availability: mark a device offline after a timeout and tell someone. Also config-as-code. No Zigbee hardware needed. | PROMPT.md phase 6 offline alert (any bedroom device unavailable 10 minutes, Companion app notification). Also catches a lapsed Tuya IoT trial. |
| esphome/esphome | Config-as-code with secrets kept out of the repo. The IR Remote Climate component lists Toshiba, so an ESP32 IR blaster with HA's native infrared platform (2026.4) is the local Plan B for the aircon. Not now: needs new hardware and flashing. | CLAUDE.md "Config as code"; this file |
| Gamer92000/echo-dot-assist | Can't run on a HomePod (finding 21). Its PLAN.md style: `[x]`/`[~]`/`[ ]` markers, a marker for steps that need the hardware in hand, dated measurements, and an undo note for every install step. | CLAUDE.md "Log format"; the project log; tests/smoke-test.md |
| open-jarvis/openjarvis | `jarvis doctor`, a single command that checks the whole setup. Latency and cost treated as things you measure. Local first, cloud only when needed. Skills as the agent's tools. Learning from your own traces. | scripts/doctor.sh; timings in tests/smoke-test.md; phase 7: "Prefer handling commands locally", HA scripts as the agent's tools, Haiku plus a spend limit, monthly review of the debug history; ha/agent/instructions.md |
| homebridge/homebridge | Nothing. It does the same job as HA's HomeKit Bridge; running both would show every device twice. | n/a |
| blakeblackshear/frigate | Nothing. Camera recorder; no cameras here. | n/a |
| "Jarvis" assistants (e.g. mattmaas/Jarvis-Assistant-for-HASS) | The persona habit only: short spoken replies and one clear action. Their code isn't used; HA's own Anthropic integration does the job. | ha/agent/instructions.md |

Not checked in full: the Homebridge, Zigbee2MQTT core and Frigate code. The availability and config-as-code ideas come from Zigbee2MQTT's and ESPHome's docs, not their source.

scripts/doctor.sh was tested on Linux with stand-in commands (fake pmset, fdesetup, utmctl, tailscale and a local server returning 401). It has not run on the Mac yet, so the first real run in phase 1 may need small fixes to how it reads command output.
