#!/bin/bash
# Health check for the bedroom smart home host (Mac mini running HAOS in UTM).
# Read-only: it changes nothing. Idea borrowed from OpenJarvis's `jarvis doctor`.
#
# Usage: scripts/doctor.sh
# Settings come from scripts/doctor.conf (copy doctor.conf.example; the real file is not committed).

set -u

here="$(cd "$(dirname "$0")" && pwd)"
conf="$here/doctor.conf"
if [ -f "$conf" ]; then
  # shellcheck source=/dev/null
  . "$conf"
fi

VM_NAME="${VM_NAME:-Home Assistant}"
HA_LAN_URL="${HA_LAN_URL:-http://homeassistant.local:8123}"
HA_TS_URL="${HA_TS_URL:-}"
UTMCTL="${UTMCTL:-/Applications/UTM.app/Contents/MacOS/utmctl}"
TAILSCALE="${TAILSCALE:-}"

failures=0
pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }
skip() { printf 'SKIP  %s\n' "$1"; }

# 1. Mac never sleeps and restarts after a power failure.
if command -v pmset >/dev/null 2>&1; then
  settings="$(pmset -g)"
  sleep_val="$(printf '%s\n' "$settings" | awk '$1 == "sleep" {print $2; exit}')"
  restart_val="$(printf '%s\n' "$settings" | awk '$1 == "autorestart" {print $2; exit}')"
  if [ "$sleep_val" = "0" ]; then pass "Mac system sleep is off"; else fail "Mac system sleep is '${sleep_val:-unknown}', expected 0"; fi
  if [ "$restart_val" = "1" ]; then pass "Mac restarts after power failure"; else fail "autorestart is '${restart_val:-unknown}', expected 1"; fi
else
  skip "pmset not found (not macOS)"
fi

# 2. FileVault (decision: off, so the Mac boots straight to auto-login after a power cut).
if command -v fdesetup >/dev/null 2>&1; then
  fv="$(fdesetup status 2>/dev/null)"
  case "$fv" in
    *"FileVault is Off"*) pass "FileVault is off (auto-login possible)" ;;
    *) fail "FileVault: ${fv%.}. HA will not come back after a power cut until someone logs in" ;;
  esac
else
  skip "fdesetup not found (not macOS)"
fi

# 3. The HAOS VM is running.
if [ -x "$UTMCTL" ]; then
  vm_status="$("$UTMCTL" status "$VM_NAME" 2>&1)"
  if [ "$vm_status" = "started" ]; then pass "VM '$VM_NAME' is running"; else fail "VM '$VM_NAME' status: $vm_status"; fi
else
  skip "utmctl not found at $UTMCTL"
fi

# 4. HA answers on the LAN. /api/ returns 401 without a token when HA is up.
check_ha() {
  label="$1"; url="$2"
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$url/api/" 2>/dev/null)"
  if [ "$code" = "401" ]; then pass "$label answers ($url)"; else fail "$label: HTTP ${code:-none} from $url/api/, expected 401"; fi
}
check_ha "HA on the LAN" "$HA_LAN_URL"

# 5. HA answers over Tailscale HTTPS (needed by Claude Code's MCP connection).
if [ -n "$HA_TS_URL" ]; then
  check_ha "HA over Tailscale HTTPS" "$HA_TS_URL"
else
  skip "HA_TS_URL not set (set it after phase 2)"
fi

# 6. Tailscale is connected on the Mac.
if [ -z "$TAILSCALE" ]; then
  if command -v tailscale >/dev/null 2>&1; then
    TAILSCALE="$(command -v tailscale)"
  elif [ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]; then
    TAILSCALE=/Applications/Tailscale.app/Contents/MacOS/Tailscale
  fi
fi
if [ -n "$TAILSCALE" ]; then
  if "$TAILSCALE" status >/dev/null 2>&1; then pass "Tailscale is connected on the Mac"; else fail "Tailscale is not connected on the Mac"; fi
else
  skip "Tailscale CLI not found (install in phase 2)"
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "All checks passed."
else
  echo "$failures check(s) failed."
fi
exit "$failures"
