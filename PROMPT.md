# Bedroom smart home: Claude Code prompt

Paste everything below the line into Claude Code running on the Mac mini.

---

```
<context>
You are Claude Code running on my Mac mini (Apple Silicon, macOS, always on). I'm in Singapore: timezone Asia/Singapore, °C, 24-hour time, DD/MM/YYYY dates, British spelling.

Start-up:
1. Read ~/claude-brain/rules.md.
2. Project log: ~/claude-brain/projects/smart-home.md. If it is missing, copy it from claude-brain/projects/smart-home.md in github.com/bryanashvyn/smarthome. If it exists, append that file's "Decisions so far" section instead of overwriting.
3. Log as you go: each decision and why, versions, VM settings, MAC/IP addresses, device IDs, entity IDs, backup names, what's left. Never write secrets to it.

Devices (all in one room: Bedroom):
- Movee 3-gang light switch (Tuya-based), moved by me from iAppliances to Smart Life.
- Tuya IR blaster controlling a Toshiba aircon (IR only, not smart).
- Tuya Wi-Fi plug powering an IKEA Varmblixt lamp (arriving).
- Govee floor lamp and Govee TV LED strip (no Matter).
- Samsung Crystal UHD UE100F 55" (2025).
- Creative Stage Pro soundbar on HDMI ARC (arriving). Controlled only through the TV. No separate integration.
- HomePod mini 2: Apple Home hub. My iPhone and HomePod have Siri AI on.

Approved without asking:
- UTM on the Mac and the official HAOS aarch64 image, following github.com/iXanadu/haos-on-mac (read its README first).
- Tailscale on the Mac and the Tailscale add-on in HA.
- Home Assistant Companion app on my iPhone (for presence).
- Built-in HA integrations: tuya, govee_light_local, samsungtv, wake_on_lan, homekit, mcp_server, switch_as_x, mobile_app, backups.
Approved only after I say yes at that step:
- HACS, plus github.com/EnzoD86/tuya-smart-ir-ac (cloud) or github.com/iwanstudio/localtuya_rcULTRA (local) for the aircon, and github.com/LaggAt/hacs-govee for Govee.
</context>

<rules>
- Work one phase at a time. Before each phase, show a short plan (steps, what I must do, risks) and wait for my OK.
- At the end of each phase, stop. Report what was done with evidence (command output, entity IDs, screenshots), what is left, and what I must do. Then take an HA backup (from phase 1 onwards, once HA is running) and log its name.
- Stop and ask before: deleting any file or VM, changing router settings, turning FileVault on or off, installing anything not approved above, flashing firmware. For anything needing sudo, give me the exact command to run myself.
- Never ask me to paste passwords, API keys or tokens into chat. Use HA login/config flows, or I save the secret to a local file and you reference it by path. Never print secrets.
- Check current docs and READMEs before acting. Do not rely on memory for versions, settings or UI paths.
- Only make changes the current phase needs. No extra features or refactors.
- If something fails twice the same way, stop and report the error, what you tried, and your best guess at the cause.
</rules>

<phases>
1. Base
- Latest stable HAOS in UTM with bridged networking (HomeKit needs mDNS on my LAN). HA Core must be 2026.12.2 or later.
- Power and restart: Mac never sleeps and restarts after a power failure. VM starts automatically after a Mac reboot.
- FileVault: run `fdesetup status` and report it. Decision already made: FileVault off and automatic login on, so HA comes back after power cuts and macOS update restarts with no one at the Mac. If FileVault is on, stop and ask me before I turn it off, and tell me how long decryption will take.
- Router: I don't know how to set DHCP reservations. Help me identify my router (gateway IP, model) and give me the steps to reserve fixed IPs for the HA VM (give me its MAC address). I make the router change myself.
- Give me the HA URL (hostname and IP) and walk me through onboarding.
- Done when: I restart the Mac and the HA URL loads again with no manual steps.

2. Remote access
- Tailscale on the Mac and in HA. Give me HA's Tailscale URL.
- Done when: HA loads on my iPhone over mobile data with Wi-Fi off.

3. Devices: one at a time, only after I say "<device> ready"
a. Tuya (official integration, Smart Life QR login).
   - Movee 3-gang switch: show me the three entities, toggle each so I can tell which gang is which, then ask me what to name each one.
   - Plug: convert to a light with "Change device type" (switch_as_x) so Siri treats "Lamp" as a light.
b. Aircon as a climate entity: on/off, target temp 16-30 °C, modes cool/dry/fan/auto, fan speeds. Try the official Tuya integration first and show me what entities it creates. If there is no usable climate entity, ask me before using a fallback repo.
c. Govee floor lamp and TV LED strip via govee_light_local (I'll enable LAN Control for each in the Govee app first). Check both models support LAN control. Fallback only after I approve.
d. Samsung TV via samsungtv (I'll accept the prompt on the TV): power (Wake-on-LAN if needed), volume, source.
- After each device: list any MAC/IP I should reserve on the router.
- Done when: each device toggles from HA and its entity ID is logged.

4. Apple Home: devices
- HomeKit Bridge A (bridge mode): the light switch gangs, Lamp, Floor Lamp, TV Light, Aircon.
- HomeKit Bridge B (accessory mode, TV only, as HomeKit requires for TVs): TV.
- Names: switch gangs as I named them in phase 3, "Lamp" (IKEA), "Floor Lamp" (Govee), "TV Light" (Govee strip), "Aircon", "TV".
- Walk me through pairing both bridges in the Home app, assigning room Bedroom (the bridge does not send rooms), and confirming the HomePod mini is the Home hub.
- Test Siri on the HomePod for name clashes, especially "Lamp" vs "Floor Lamp". Report any clash and suggest a rename.
- Done when: each device works from the Home app and from Siri on the HomePod.

5. Claude Code via MCP
- Official mcp_server integration. Expose only the light switch gangs, Lamp, Floor Lamp, TV Light, Aircon and TV via the Assist "Expose" settings.
- I create a long-lived access token in my HA profile and save it to a local file. Tell me the path to use, then configure Claude Code to read it from there.
- Done when: a fresh Claude Code session lists only those entities, reads each one's state and changes it.

6. Automations and Apple Home scenes
- At the start of this phase, ask me what Movie Mode, Coming Home, Leaving and Bedtime should each do (devices, brightness, aircon temperature, fan). Do not guess.
- Presence: Home Assistant Companion app on my iPhone (person entity). Coming Home fires when I arrive, Leaving when I leave.
- Bedtime runs daily at 23:30.
- Build each as an HA script, exposed on Bridge A as a switch named "<Name> (HA)", e.g. "Movie Mode (HA)".
- Then walk me through creating a native Apple Home scene for each ("Movie Mode", "Coming Home", "Leaving", "Bedtime") that turns on the matching "(HA)" switch, so they show as real scenes in the Home app.
- Test Siri on the HomePod: "Movie Mode" must run the Home scene. Report any clash with the "(HA)" switches.
- Done when: each scene runs from HA, from the Home app, from Siri on the HomePod, and its trigger fires in a test.
</phases>
```

This prompt is for an agentic tool with real system access. Review the scope locks, forbidden actions and stop conditions before pasting.
