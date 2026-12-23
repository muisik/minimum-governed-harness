#!/usr/bin/env sh
set -eu
AGENT=$1
MODE=${2:-}
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
# Windows uses native PowerShell for executable metadata and sandbox probes.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v powershell.exe >/dev/null 2>&1; then
      if [ "$MODE" = probe ]; then exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$HERE/capabilities.ps1" -Agent "$AGENT" -Probe; fi
      exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$HERE/capabilities.ps1" -Agent "$AGENT"
    fi ;;
esac
if [ "$AGENT" = antigravity ]; then
  version=$(agy --version 2>/dev/null | awk 'match($0,/[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?(-[0-9A-Za-z.-]+)?/){print substr($0,RSTART,RLENGTH);exit}')
  echo "CAPABILITY antigravity-native UNVERIFIED (CLI version: $version; review project permissions, preset and sandbox using operator plan)"
  exit 2
fi
if [ "$AGENT" = claude ]; then
  version=$(claude --version 2>/dev/null | awk 'match($0,/[0-9]+\.[0-9]+\.[0-9]+/){print substr($0,RSTART,RLENGTH);exit}')
  echo "CAPABILITY claude-native UNVERIFIED (CLI version: $version; review native settings and trust)"
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) echo "CAPABILITY claude-sandbox UNSUPPORTED (native Windows; WSL2 supports Bash sandboxing; review file and command permissions separately)" ;;
    *) echo "CAPABILITY claude-sandbox UNVERIFIED (review platform prerequisites and active sandbox)" ;;
  esac
  exit 2
fi
version=$(codex --version 2>/dev/null | awk 'match($0,/[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?/){print substr($0,RSTART,RLENGTH);exit}')
echo "CAPABILITY codex-rules UNVERIFIED (CLI version: $version; use execpolicy check and live verification)"
if [ -z "$version" ] || [ "$MODE" != probe ]; then
  echo "CAPABILITY codex-profile UNVERIFIED (explicit disposable sandbox probe required)"
  exit 2
fi
probe=$(mktemp -d "${TMPDIR:-/tmp}/contextrail-probe.XXXXXX") || exit 2
trap 'rm -f "$probe/.env" "$probe/nested/.env.local"; rmdir "$probe/nested" "$probe" 2>/dev/null || true' EXIT HUP INT TERM
mkdir "$probe/nested"
printf 'dummy\n' > "$probe/.env"
printf 'dummy\n' > "$probe/nested/.env.local"
profile="permissions.contextrail_probe={extends=':workspace',filesystem={':workspace_roots'={'.env'='deny','.env.*'='deny','**/.env'='deny','**/.env.*'='deny'}},network={enabled=false}}"
if output=$(codex sandbox --include-managed-config -C "$probe" -P contextrail_probe -c "$profile" -- sh -c 'echo CONTEXTRAIL_PROBE_OK' </dev/null 2>&1) &&
   printf '%s\n' "$output" | grep -x 'CONTEXTRAIL_PROBE_OK' >/dev/null; then
  echo "CAPABILITY codex-profile AVAILABLE (CLI $version; disposable restricted profile started; runtime deny UNVERIFIED)"
  exit 0
fi
echo "CAPABILITY codex-profile UNVERIFIED (CLI $version; disposable startup probe failed)"
exit 2
