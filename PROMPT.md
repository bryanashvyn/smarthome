# Bedroom smart home: Claude Code prompt

Paste everything below the line into Claude Code running on the Mac mini.
Background and sources for the choices in it: RESEARCH.md.

---

```
<context>
You are Claude Code running on my Mac mini (Apple Silicon, macOS, always on). I'm in Singapore: timezone Asia/Singapore, °C, 24-hour time, DD/MM/YYYY dates, British spelling.

How the finished setup works: Home Assistant (HA) is the single brain. I control it three ways: Siri on the HomePod mini 2 for quick commands (through HomeKit Bridge), the Apple Home app, and a Claude agent inside HA (the official Anthropic integration) that I talk to from my iPhone for anything vaguer than on/off. You, Claude Code, connect through MCP to set up, test and troubleshoot.

Start-up:
1. Read ~/claude-brain/rules.md.
2. Clone github.com/bryanashvyn/smarthome (branch claude/youthful-feynman-j6suxi, unless I've merged it) and work inside it. Read and follow its CLAUDE.md: standing rules, safety habits, config-as-code, log format and health checks.
3. Project log: ~/claude-brain/projects/smart-home.md. If it is missing, copy it from claude-brain/projects/smart-home.md in the repo. If it exists, append that file's "Decisions so far" section instead of overwriting.
4. Read RESEARCH.md in the repo. It records what was checked on 15/12/2026 and why each choice below was made.
5. Log as you go: each decision and why, versions, VM settings, MAC/IP addresses, device IDs, entity IDs, backup names, test results, what's left. Never write secrets to it.

Devices (all in one room: Bedroom):
- Movee 3-gang light switch, moved by me from iAppliances to Smart Life.
- Tuya IR blaster controlling a Toshiba aircon (IR only, not smart).
- Tuya Wi-Fi plug powering an IKEA Varmblixt lamp, named "Donut Lamp" (arriving).
- Second Tuya Wi-Fi plug (to buy) powering an older, non-smart LED sign above the bed. Its own dimmer stays at a fixed level; HA only switches it on and off. Name: "LED Sign" (to confirm).
- Govee Floor Lamp Basic, H6076 (hardware 3.01.01), and Govee DreamView T1 TV backlight, H6199 (hardware 3.02.01). No Matter.
- Samsung Crystal UHD UE100F 55" (2025).
- Creative Stage Pro soundbar on HDMI ARC (arriving). Controlled only through the TV. No separate integration.
- HomePod mini 2: Apple Home hub. My iPhone and HomePod have Siri AI on.

Approved without asking:
- Homebrew (if missing), UTM, and qemu (only for `qemu-img` to resize the disk).
- Official HAOS generic-aarch64 qcow2 image from github.com/home-assistant/operating-system/releases. Verify it against the release's SHA256SUMS.
- Tailscale on the Mac and the official Tailscale add-on in HA.
- Home Assistant Companion app on my iPhone (for presence).
- Built-in HA integrations: tuya, govee_light_local, samsungtv, wake_on_lan, homekit, mcp_server, switch_as_x, mobile_app, backups, anthropic.
- An Anthropic API account for the Claude agent (phase 7). It is paid per use. I create the key and type it into HA's own setup form, never into chat.
- A shared folder on the Mac (macOS File Sharing) as a network backup location for HA.
- The home-assistant-best-practices skill for Claude Code (github.com/homeassistant-ai/skills, installed as a Claude Code plugin). It's guidance text for you, not something installed in HA.
Approved only after I say yes at that step:
- HACS.
- Aircon: github.com/EnzoD86/tuya-smart-ir-ac.
- Govee: github.com/wez/govee2mqtt (with the Mosquitto broker add-on), else github.com/LaggAt/hacs-govee.
- TV: github.com/ollo69/ha-samsungtv-smart.
</context>

<rules>
- Work one phase at a time. Before each phase, show a short plan (steps, what I must do, risks) and wait for my OK.
- At the end of each phase, stop. Report what was done with evidence (command output, entity IDs, screenshots), what is left, and what I must do. Then take an HA backup (once HA is running) and log its name.
- Stop and ask before: deleting any file or VM, changing router settings, turning FileVault on or off, installing anything not approved above, flashing firmware. For anything needing sudo, give me the exact command to run myself.
- Never ask me to paste passwords, API keys or tokens into chat. Use HA login/config flows and OAuth sign-ins. Never print secrets.
- You have no admin access to Home Assistant. For HA settings, walk me through the UI step by step. For scripts and YAML, give me the exact text to paste into the HA editor.
- Check current docs and READMEs before acting. Do not rely on memory for versions, settings or UI paths.
- Only make changes the current phase needs. No extra features or refactors.
- If something fails twice the same way, stop and report the error, what you tried, and your best guess at the cause.
- Also follow CLAUDE.md in the repo. If it and this prompt disagree, stop and ask me.
</rules>

<phases>
1. Base
- Follow only "Phase 1: HAOS Virtual Machine" of github.com/iXanadu/haos-on-mac. Skip its Ollama, voice, memory and music phases.
- Use the latest stable HAOS generic-aarch64 release (18.4 on 15/12/2026; 18.5 is Raspberry Pi only). HA Core must update to 2026.12.2 or later.
- UTM settings from that guide: Emulate (QEMU backend), not Virtualize, because HAOS does not boot on Apple Virtualization. ARM64, 4096 MB RAM, 2 cores, VirtIO disk, resize the disk to 64G before first boot, network Bridged (Advanced) on the Mac's active interface.
- VM starts at login: UTM's documented method (Shortcuts "Start Virtual Machine" action, added to Login Items).
- Mac never sleeps and restarts after a power failure.
- FileVault: run `fdesetup status` and report it. Decision already made: FileVault off and automatic login on, so HA comes back after power cuts and macOS update restarts with no one at the Mac. If FileVault is on, stop and ask me before I turn it off, and tell me how long decryption will take.
- Router: I don't know how to set DHCP reservations. Help me identify my router (gateway IP, model) and give me the steps to reserve fixed IPs for the HA VM (give me its MAC address). I make the router change myself.
- Give me the HA URL (hostname and IP) and walk me through onboarding. Since HA 2026.8 a new HAOS install serves on port 80, so the URL is likely http://homeassistant.local with no :8123. Check which port it uses.
- Automatic backups, so I never have to remember them: walk me through making a folder on the Mac shared over SMB (System Settings > General > Sharing > File Sharing), adding it in HA as network storage for backups (Settings > System > Storage > Add network storage), then Settings > System > Backups > Set up backups: daily, keep 7, saved to both the VM and the Mac folder. I download the emergency kit (it holds the backup encryption key) and store it in my password manager, not in the repo or the log. This keeps a copy outside the VM if its disk dies.
- Set up scripts/doctor.sh: copy scripts/doctor.conf.example to scripts/doctor.conf with the VM name and the HA URL found above.
- Done when: I restart the Mac, the HA URL loads again with no manual steps, and scripts/doctor.sh passes (the Tailscale checks may skip).

2. Remote access (HTTPS)
- Tailscale on the Mac (so I can reach the Mac itself remotely) and the Tailscale add-on in HA with Tailscale Serve, giving HA an HTTPS address like https://homeassistant.<tailnet>.ts.net. Walk me through enabling HTTPS certificates in the Tailscale admin console, then the reverse-proxy settings HA needs: since HA 2026.8 these are in the UI, not configuration.yaml (Settings > System > Network > HTTP server: turn on Trust X-Forwarded-For, add 127.0.0.1 to Trusted proxies). Saving restarts HA and asks me to confirm within 5 minutes.
- Add the HTTPS URL to scripts/doctor.conf as HA_TS_URL.
- Done when: the HTTPS URL loads HA on my iPhone over mobile data with Wi-Fi off, and scripts/doctor.sh passes every check.

3. Claude Code via MCP
- Claude Code only connects to MCP servers over HTTPS, so use the Tailscale HTTPS URL from phase 2.
- Enable the Model Context Protocol integration (Settings > System > AI). Use the Device control URL only (/api/mcp/assist). It can only see entities exposed to voice assistants. Do not use the main URL; it can include the admin "Home Assistant" tool set.
- Walk me through creating a separate HA user "Claude Code": not an administrator. Leave "Can only log in from the local network" off: HA treats Tailscale addresses (100.x) as remote, so a local-only user can't log in through the HTTPS URL (HA issue #184221). The Device control URL works without admin rights and only sees exposed entities, which is the real limit. Claude Code never uses my own HA login.
- Connect: `claude mcp add --transport http home-assistant <https-url>/api/mcp/assist`, then `claude mcp login home-assistant`. I log in to HA in the browser as the "Claude Code" user (OAuth). No access token is created or stored by hand.
- Claude Code permissions: allow the read-only live-context tool without asking. Leave every tool that changes a device on "ask".
- Install the home-assistant-best-practices skill (homeassistant-ai/skills) as a Claude Code plugin.
- Done when: `/mcp` shows home-assistant connected and you can call its live-context tool (it will show few or no entities until phase 4).

4. Devices: one at a time, only after I say "<device> ready"
After each device: expose only its entities to voice assistants (Settings > Voice assistants > Expose), then prove you can read and change its state through MCP. List any MAC/IP I should reserve on the router.
a. Tuya (official integration). I get my User Code from Smart Life (Me > gear > Account and Security), then scan the QR code.
   - Movee 3-gang switch: it appears as child devices "Channel 1/2/3". Toggle each so I can tell which gang is which, then ask me what to name each one.
   - Plug: convert to a light with "Change device type" (switch_as_x) and name it "Donut Lamp", so Siri treats it as a light.
   - LED sign plug: same, convert to a light and give it the name in the log. Set the sign's dimmer to the level I like, then cut and restore power with the plug once to check the sign comes back on at that level. If it doesn't, tell me.
b. Aircon as a climate entity: on/off, target temp 16-30 °C, modes cool/dry/fan/auto, fan speeds.
   - First check what the official Tuya integration created for the IR hub (download its diagnostics and read status/function). It is expected to give no usable aircon control.
   - Check whether the IR hub also has a temperature or humidity sensor (many Tuya IR hubs do). If it does, expose it too: it lets automations and the Claude agent know the real room temperature.
   - The aircon only knows what HA last sent it. If I use the Toshiba remote, HA goes out of sync. Remind me to put the remote away and use Siri, the Home app or the agent instead.
   - If not, ask me before installing HACS and EnzoD86/tuya-smart-ir-ac. Walk me through its Tuya IoT cloud project (IoT Core + IR Control Hub Open Services, data centre matching my Smart Life account) and the Device IDs it needs. I enter the Access ID and Secret in HA's own setup form, never in chat. Log the IoT Core trial expiry date.
c. Govee. I enable LAN Control for each in the Govee app first (Device settings).
   - Floor Lamp (H6076): on govee_light_local's supported list and Govee's LAN API list, so full control (brightness, colour) locally.
   - TV Light (DreamView T1, H6199): not on govee_light_local's supported list, and probably has no LAN Control switch at all. Check the Govee app first. If there's no LAN switch, ask me before installing govee2mqtt (with Mosquitto) and use its cloud Platform API: I request a Govee API key in the Govee app and type it into the add-on's own config, never into chat. hacs-govee is the second fallback.
   - DreamView sync (the floor lamp following the TV picture) stays in the Govee app; HA can't do it. To start it from HA: I make a Tap-to-Run in the Govee app that starts the sync. With my approval, govee2mqtt gets my Govee email and password in its own config (never in chat) so it can show Tap-to-Runs as HA scenes. This uses Govee's unofficial IoT connection, which an app update can break. Test that the scene starts the sync and log the result.
d. Samsung TV via samsungtv (I'll accept the prompt on the TV): power, volume, source. Check which TV setting allows power-on over the network and walk me through it. Turn on Anynet+ (HDMI-CEC) so the soundbar follows the TV. Fallback only after I approve: ha-samsungtv-smart.
- Done when: each device passes its rows of tests/smoke-test.md (HA and MCP steps; Home app and Siri come in phase 5), and its entity ID is logged.

5. Apple Home: devices
- Before pairing, confirm every entity ID and name is final and logged. Renaming after pairing can break Home app scenes and HA scripts.
- HomeKit Bridge A (bridge mode): the light switch gangs, Donut Lamp, LED Sign, Floor Lamp, TV Light, Aircon.
- HomeKit Bridge B (accessory mode, TV only, as HomeKit requires for TVs): TV.
- Names: switch gangs as I named them in phase 4, "Donut Lamp" (IKEA), the LED sign under its logged name, "Floor Lamp" (Govee), "TV Light" (Govee strip), "Aircon", "TV".
- Walk me through pairing both bridges in the Home app, assigning room Bedroom (the bridge does not send rooms), and confirming the HomePod mini is the Home hub.
- Test Siri on the HomePod for name clashes, especially "Donut Lamp" vs "Floor Lamp". Report any clash and suggest a rename.
- Done when: the full tests/smoke-test.md passes for every device, including the Home app and Siri columns.

6. Automations and Apple Home scenes
- At the start of this phase, ask me what Movie Mode, Coming Home, Leaving and Bedtime should each do (devices, brightness, aircon temperature, fan). Do not guess.
- Presence: Home Assistant Companion app on my iPhone (person entity). Coming Home fires when I arrive, Leaving when I leave.
- Bedtime runs daily at 23:30.
- Movie Mode: if the DreamView Tap-to-Run scene works (phase 4c), Movie Mode triggers it and must not set colour or brightness on the Floor Lamp or TV Light, or the sync stops.
- Build each as an HA script, exposed on Bridge A as a switch named "<Name> (HA)", e.g. "Movie Mode (HA)". Write the YAML into ha/packages/bedroom.yaml in the repo first, following the home-assistant-best-practices skill, then give me the YAML to paste into HA.
- Offline alert (idea from Zigbee2MQTT's device availability): an automation that sends a notification to my iPhone through the Companion app when any bedroom device has been unavailable for 10 minutes. This also warns me if the Tuya IoT trial lapses and the aircon drops out.
- Tuya trial reminder (only if EnzoD86 is used): a date helper holding the IoT Core trial expiry from the log, and an automation that notifies my iPhone 14 days before it. When I renew, I only change the date.
- Then walk me through creating a native Apple Home scene for each ("Movie Mode", "Coming Home", "Leaving", "Bedtime") that turns on the matching "(HA)" switch, so they show as real scenes in the Home app.
- Test Siri on the HomePod: "Movie Mode" must run the Home scene. Report any clash with the "(HA)" switches.
- Done when: each scene runs from HA, from the Home app, from Siri on the HomePod, its trigger fires in a test, the offline alert reaches my iPhone in the smoke test, and ha/packages/bedroom.yaml matches what's in HA.

7. Claude agent in HA
Goal: I can say things like "it's a bit warm", "get the room ready for bed" or "is anything still on?" from my iPhone, and a Claude agent inside HA works out what to do. Simple commands are still handled by HA itself, instantly and for free. Siri on the HomePod stays as it is for quick commands; no Siri Shortcuts.
- I create an Anthropic Console account, add billing and create an API key (walk me through it, check the current Console pages first). I set a monthly spend limit there (suggest USD 5). Estimated real use is well under that: see RESEARCH.md.
- Add the Anthropic integration (Settings > Devices & services > Add integration > Anthropic). I paste the key into its form myself.
- Agent options: turn off Recommended settings. Model: the current Haiku model (fast and cheap; check the models overview for the name). AI tools: Device control only, never the "Home Assistant" admin set. Web search and code execution off (they cost extra and aren't needed). Thinking: the lowest setting, for speed. Instructions: paste ha/agent/instructions.md from the repo.
- Create an assistant (Settings > Voice assistants > Add assistant) named "Claude", conversation agent: the Anthropic agent, "Prefer handling commands locally" on, so HA's built-in sentences catch simple commands before Claude is called.
- iPhone: in the Companion app's Assist settings turn on On-device STT and On-device TTS (Apple does the speech, so HA needs no speech engines). Set the Action button (if my iPhone has one) or a Control Centre / Lock Screen control to Assist with the "Claude" assistant.
- Run the agent rows of tests/smoke-test.md. For each, open the assistant's debug view (Settings > Voice assistants > Claude > Debug) to see whether HA handled it locally or Claude did, and how long it took. Log the times.
- Done when: every agent row passes, a vague request makes a sensible change, the debug view shows simple commands handled locally, and the next day's cost in the Anthropic Console is logged.
- Monthly (part of the smoke test): look at the debug history for requests I repeat. Turn each repeat into a script or a custom sentence so HA handles it locally next time: faster and free. This is OpenJarvis's "learn from your own traces" idea in its simplest form.
</phases>
```

This prompt is for an agentic tool with real system access. Review the scope locks, forbidden actions and stop conditions before pasting.
