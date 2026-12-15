# Bedroom smart home: standing rules for Claude Code

Home Assistant (HAOS in a UTM VM on Bryan's Mac mini) is the single brain for the bedroom. Devices are controlled by Siri on the HomePod mini 2 (through HomeKit Bridge), the Apple Home app, and a Claude agent inside HA (Anthropic integration, talked to from Bryan's iPhone). Claude Code connects through HA's MCP server to set up, test and troubleshoot.

- What to build, phase by phase: PROMPT.md
- Why each choice was made, with sources: RESEARCH.md
- Progress, decisions, IDs and versions: claude-brain/projects/smart-home.md (the live copy is ~/claude-brain/projects/smart-home.md on the Mac)

Bryan is in Singapore: Asia/Singapore time, °C, 24-hour time, DD/MM/YYYY dates, British spelling.

## Rules

- Work one phase at a time. Before each phase, show a short plan (steps, what Bryan must do, risks) and wait for his OK.
- At the end of each phase, stop. Report what was done with evidence (command output, entity IDs, screenshots), what is left, and what Bryan must do.
- Stop and ask before: deleting any file or VM, changing router settings, turning FileVault on or off, installing anything not approved in PROMPT.md, flashing firmware. For anything needing sudo, give Bryan the exact command to run himself.
- Never ask Bryan to paste passwords, API keys or tokens into chat. Use HA login/config flows and OAuth sign-ins. Never print secrets.
- Claude Code has no admin access to Home Assistant. For HA settings, walk Bryan through the UI step by step. For scripts and YAML, give him the exact text to paste.
- Check current docs and READMEs before acting. Do not rely on memory for versions, settings or UI paths.
- Only make changes the current phase needs. No extra features or refactors.
- If something fails twice the same way, stop and report the error, what you tried, and your best guess at the cause.

## Safety habits (borrowed from ha-mcp and the homeassistant-ai skills)

- Before any HA configuration change: take an HA backup, and after the change run Developer tools > YAML > Check configuration before any restart.
- Claude Code logs in to HA's MCP server as its own non-admin HA user ("Claude Code"), never as Bryan.
- Reading state needs no confirmation. Changing a device's state through MCP asks Bryan first, except during a smoke test he has started.
- Entity IDs and names are final before HomeKit pairing (phase 5). Renaming later can break Home app scenes, HA scripts and automations. If a rename is unavoidable, follow the safe-refactoring guidance in the home-assistant-best-practices skill and re-test with tests/smoke-test.md.
- A git copy of the YAML is not a backup. HA's own backups are.

## Config as code (borrowed from ESPHome and Zigbee2MQTT)

- Every script, automation and helper written for HA is kept in ha/packages/bedroom.yaml in this repo first, then pasted into HA. The repo copy is the reference for what HA should contain.
- The Claude agent's instructions live in ha/agent/instructions.md. Change them there first, then paste them into HA.
- Secrets never go in the repo. If HA YAML needs one, it uses `!secret name`, and secrets.yaml stays on the HA VM only (it is in .gitignore).
- Use the home-assistant-best-practices skill when writing HA YAML: native triggers and conditions over Jinja templates, entity_id not device_id, a deliberate automation mode on every automation.

## Log format (borrowed from echo-dot-assist's PLAN.md)

- Status markers: `[x]` done, `[~]` partly done (say what is missing), `[ ]` open.
- Mark steps that need Bryan in person with **(you)**, e.g. pressing a button on a device or scanning a QR code.
- Every measurement and test result gets a date and the number, e.g. "15/12/2026: Siri to Donut Lamp on, about 1.5 s".
- Every install step gets an undo note: how to remove it or go back.

## Health checks (borrowed from OpenJarvis's `jarvis doctor`)

- scripts/doctor.sh checks the Mac and the VM in one go. Run it at the end of phases 1 and 2, after any macOS or HA update, and whenever something seems off.
- tests/smoke-test.md checks every device end to end (HA, Claude Code via MCP, Home app, Siri, and the Claude agent after phase 7). Run it after each device is added, after HA updates, and once a month.
