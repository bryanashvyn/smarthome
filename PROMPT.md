# Bedroom smart home: Claude Code prompt

Paste everything below the line into Claude Code running on the Mac mini.
Background and sources for the choices in it: RESEARCH.md.

---

```
<context>
You are Claude Code running on my Mac mini (Apple Silicon, macOS, always on). I'm in Singapore: timezone Asia/Singapore, °C, 24-hour time, DD/MM/YYYY dates, British spelling.

Start-up:
1. Read ~/claude-brain/rules.md.
2. Project log: ~/claude-brain/projects/smart-home.md. If it is missing, copy it from claude-brain/projects/smart-home.md in github.com/bryanashvyn/smarthome. If it exists, append that file's "Decisions so far" section instead of overwriting.
3. Read RESEARCH.md in the same repo. It records what was checked on 15/12/2026 and why each choice below was made.
4. Log as you go: each decision and why, versions, VM settings, MAC/IP addresses, device IDs, entity IDs, backup names, what's left. Never write secrets to it.

Devices (all in one room: Bedroom):
- Movee 3-gang light switch, moved by me from iAppliances to Smart Life.
- Tuya IR blaster controlling a Toshiba aircon (IR only, not smart).
- Tuya Wi-Fi plug powering an IKEA Varmblixt lamp (arriving).
- Govee floor lamp and Govee TV LED strip (no Matter).
- Samsung Crystal UHD UE100F 55" (2025).
- Creative Stage Pro soundbar on HDMI ARC (arriving). Controlled only through the TV. No separate integration.
- HomePod mini 2: Apple Home hub. My iPhone and HomePod have Siri AI on.

Approved without asking:
- Homebrew (if missing), UTM, and qemu (only for `qemu-img` to resize the disk).
- Official HAOS generic-aarch64 qcow2 image from github.com/home-assistant/operating-system/releases. Verify it against the release's SHA256SUMS.
- Tailscale on the Mac and the official Tailscale add-on in HA.
- Home Assistant Companion app on my iPhone (for presence).
- Built-in HA integrations: tuya, govee_light_local, samsungtv, wake_on_lan, homekit, mcp_server, switch_as_x, mobile_app, backups.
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
- Give me the HA URL (hostname and IP) and walk me through onboarding.
- Done when: I restart the Mac and the HA URL loads again with no manual steps.

2. Remote access (HTTPS)
- Tailscale on the Mac (so I can reach the Mac itself remotely) and the Tailscale add-on in HA with Tailscale Serve, giving HA an HTTPS address like https://homeassistant.<tailnet>.ts.net. Walk me through enabling HTTPS certificates in the Tailscale admin console and adding the reverse-proxy settings HA needs (use_x_forwarded_for, trusted_proxies 127.0.0.1) to configuration.yaml.
- Done when: the HTTPS URL loads HA on my iPhone over mobile data with Wi-Fi off.

3. Claude Code via MCP
- Claude Code only connects to MCP servers over HTTPS, so use the Tailscale HTTPS URL from phase 2.
- Enable the Model Context Protocol integration (Settings > System > AI). Use the Device control URL only (/api/mcp/assist). It can only see entities exposed to voice assistants. Do not use the main URL; it can include the admin "Home Assistant" tool set.
- Connect: `claude mcp add --transport http home-assistant <https-url>/api/mcp/assist`, then `claude mcp login home-assistant`. I log in to HA in the browser (OAuth). No access token is created or stored by hand.
- Done when: `/mcp` shows home-assistant connected and you can call its live-context tool (it will show few or no entities until phase 4).

4. Devices: one at a time, only after I say "<device> ready"
After each device: expose only its entities to voice assistants (Settings > Voice assistants > Expose), then prove you can read and change its state through MCP. List any MAC/IP I should reserve on the router.
a. Tuya (official integration). I get my User Code from Smart Life (Me > gear > Account and Security), then scan the QR code.
   - Movee 3-gang switch: it appears as child devices "Channel 1/2/3". Toggle each so I can tell which gang is which, then ask me what to name each one.
   - Plug: convert to a light with "Change device type" (switch_as_x) so Siri treats "Lamp" as a light.
b. Aircon as a climate entity: on/off, target temp 16-30 °C, modes cool/dry/fan/auto, fan speeds.
   - First check what the official Tuya integration created for the IR hub (download its diagnostics and read status/function). It is expected to give no usable aircon control.
   - If not, ask me before installing HACS and EnzoD86/tuya-smart-ir-ac. Walk me through its Tuya IoT cloud project (IoT Core + IR Control Hub Open Services, data centre matching my Smart Life account) and the Device IDs it needs. I enter the Access ID and Secret in HA's own setup form, never in chat. Log the IoT Core trial expiry date.
c. Govee floor lamp and TV LED strip via govee_light_local (I'll enable LAN Control for each in the Govee app first). Check both model numbers against the integration's supported list: an unlisted model only gets on/off. Fallback only after I approve: govee2mqtt first, hacs-govee second.
d. Samsung TV via samsungtv (I'll accept the prompt on the TV): power, volume, source. Check which TV setting allows power-on over the network and walk me through it. Turn on Anynet+ (HDMI-CEC) so the soundbar follows the TV. Fallback only after I approve: ha-samsungtv-smart.
- Done when: each device toggles from HA and from Claude Code via MCP, and its entity ID is logged.

5. Apple Home: devices
- HomeKit Bridge A (bridge mode): the light switch gangs, Lamp, Floor Lamp, TV Light, Aircon.
- HomeKit Bridge B (accessory mode, TV only, as HomeKit requires for TVs): TV.
- Names: switch gangs as I named them in phase 4, "Lamp" (IKEA), "Floor Lamp" (Govee), "TV Light" (Govee strip), "Aircon", "TV".
- Walk me through pairing both bridges in the Home app, assigning room Bedroom (the bridge does not send rooms), and confirming the HomePod mini is the Home hub.
- Test Siri on the HomePod for name clashes, especially "Lamp" vs "Floor Lamp". Report any clash and suggest a rename.
- Done when: each device works from the Home app and from Siri on the HomePod.

6. Automations and Apple Home scenes
- At the start of this phase, ask me what Movie Mode, Coming Home, Leaving and Bedtime should each do (devices, brightness, aircon temperature, fan). Do not guess.
- Presence: Home Assistant Companion app on my iPhone (person entity). Coming Home fires when I arrive, Leaving when I leave.
- Bedtime runs daily at 23:30.
- Build each as an HA script (give me the YAML to paste), exposed on Bridge A as a switch named "<Name> (HA)", e.g. "Movie Mode (HA)".
- Then walk me through creating a native Apple Home scene for each ("Movie Mode", "Coming Home", "Leaving", "Bedtime") that turns on the matching "(HA)" switch, so they show as real scenes in the Home app.
- Test Siri on the HomePod: "Movie Mode" must run the Home scene. Report any clash with the "(HA)" switches.
- Done when: each scene runs from HA, from the Home app, from Siri on the HomePod, and its trigger fires in a test.
</phases>
```

This prompt is for an agentic tool with real system access. Review the scope locks, forbidden actions and stop conditions before pasting.
