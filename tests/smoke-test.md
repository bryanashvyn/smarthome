# Smoke test: every device, every control path

Run after each device is added (phase 4), after pairing (phase 5), after every HA or macOS update, and once a month. Record each run in the project log with the date. The idea of timing every control path is borrowed from OpenJarvis, which treats latency as something to measure, not guess.

Before starting: run `scripts/doctor.sh`. All checks must pass.

## How to run

For each device, Claude Code does steps 1 to 3 through MCP. Bryan does steps 4 and 5 **(you)**. Leave every device as it was found.

1. **Read:** get its current state through MCP (live context). Note it.
2. **Change:** turn it on or off (aircon: set 25 °C cool) through MCP.
3. **Confirm:** read the state again through MCP. Bryan confirms the real device changed. IR devices (aircon) only report what HA sent, so the physical check is the real test.
4. **Home app (you):** toggle it in the Home app. Note roughly how long until it reacts.
5. **Siri (you):** say the command to the HomePod. Time from the end of the sentence to the device reacting (phone stopwatch is fine).
6. **Restore:** put it back to the state from step 1.

## Record

Copy this table into the log for each run.

| Device | Entity ID | MCP read | MCP change | Real device changed | Home app (s) | Siri phrase | Siri (s) | Notes |
|---|---|---|---|---|---|---|---|---|
| Switch gang 1 | | | | | | | | |
| Switch gang 2 | | | | | | | | |
| Switch gang 3 | | | | | | | | |
| Donut Lamp | | | | | | "Turn on the donut lamp" | | |
| LED Sign (name TBC) | | | | | | "Turn on the LED sign" | | |
| Floor Lamp | | | | | | "Turn on the floor lamp" | | |
| TV Light | | | | | | "Turn on the TV light" | | |
| Aircon | | | | | | "Set the aircon to 25 degrees" | | |
| TV | | | | | | "Turn on the TV" | | |

After phase 6, add a row for each scene (Movie Mode, Coming Home, Leaving, Bedtime) and test the offline alert: unplug the Donut Lamp plug, wait for the alert on the iPhone, plug it back in.

## Claude agent (after phase 7)

Bryan says each line to Assist on the iPhone **(you)**. Check the result on the real device, then open Settings > Voice assistants > Claude > Debug to see who handled it and how long it took.

| Say | Expected | Handled by (local / Claude) | Time (s) | Pass |
|---|---|---|---|---|
| "Turn on the floor lamp" | Floor Lamp on | should be local | | |
| "It's a bit warm in here" | Aircon 1 °C lower, one-sentence reply | Claude | | |
| "Get the room ready for bed" | Bedtime script runs | Claude | | |
| "Is anything still on?" | Correct spoken list of what's on, nothing changed | Claude | | |
| "Turn on the kitchen light" | Says it only handles the bedroom, nothing changed | Claude | | |

Monthly: also note the Anthropic Console cost for the month, and turn any request repeated three or more times in the debug history into a script or custom sentence (see PROMPT.md phase 7).

## Pass

Every row passes steps 1 to 5. Any failure: stop, log it with the error, and fix before adding the next device.
