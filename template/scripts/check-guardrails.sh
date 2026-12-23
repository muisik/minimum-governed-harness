#!/usr/bin/env sh
# Distribution trace: development repository task 0012 (not a user-project task).
# Invariant: A local candidate is never evidence of active enforcement.
set -eu
ROOT=; REQUIRE=0; PROBE=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) shift; [ "$#" -gt 0 ] || exit 2; ROOT=$1 ;;
    --require-guardrails) REQUIRE=1 ;;
    --probe-capabilities) PROBE=probe ;;
    *) echo "ERROR guardrail audit: unknown option" >&2; exit 2 ;;
  esac
  shift
done
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
[ -n "$ROOT" ] || ROOT="$SCRIPT_DIR/.."
ROOT=$(CDPATH= cd -- "$ROOT" && pwd -P)
DEFAULTS="$SCRIPT_DIR/guardrails"
# Never open a symlinked config path. Compare only the shipped candidate, never print actual values.
is_present() { [ -e "$1" ] || [ -L "$1" ]; }
compare_candidate() {
  path=$1; reference=$2; parent=$3; name=$4
  if [ -L "$parent" ] || [ -L "$path" ] || { is_present "$path" && [ ! -f "$path" ]; }; then
    printf 'GUARDRAIL %s UNVERIFIED (non-regular or linked configuration)\n' "$name"
  elif [ ! -f "$path" ]; then
    printf 'GUARDRAIL %s MISSING (candidate not present)\n' "$name"
  elif [ -f "$reference" ] && cmp -s "$path" "$reference"; then
    printf 'GUARDRAIL %s CONFIGURED (candidate matches; runtime trust and enforcement UNVERIFIED)\n' "$name"
  else
    printf 'GUARDRAIL %s UNVERIFIED (existing custom configuration; agent-assisted review)\n' "$name"
  fi
}
found=0
if command -v claude >/dev/null 2>&1 || is_present "$ROOT/.claude"; then
  found=1
  sh "$DEFAULTS/capabilities.sh" claude || true
  compare_candidate "$ROOT/.claude/settings.json" "$DEFAULTS/claude-settings.json" "$ROOT/.claude" claude
  if [ ! -L "$ROOT/.claude" ] && is_present "$ROOT/.claude/settings.local.json"; then
    echo "GUARDRAIL claude-local-override UNVERIFIED (existing local settings require review)"
  fi
  echo "RUNTIME claude UNVERIFIED (native trust, active permissions and independent authority)"
fi
if command -v codex >/dev/null 2>&1 || is_present "$ROOT/.codex"; then
  found=1
  sh "$DEFAULTS/capabilities.sh" codex "$PROBE" || true
  compare_candidate "$ROOT/.codex/config.toml" "$DEFAULTS/codex-config.toml" "$ROOT/.codex" codex
  if [ -L "$ROOT/.codex" ]; then
    echo "GUARDRAIL codex-rules UNVERIFIED (linked directory)"
  else
    compare_candidate "$ROOT/.codex/rules/contextrail.rules" "$DEFAULTS/codex.rules" "$ROOT/.codex/rules" codex-rules
  fi
  echo "RUNTIME codex UNVERIFIED (profile startup alone is not deny evidence; independent authority unverified)"
  echo "RUNTIME codex-rules UNVERIFIED (command evaluation and native trust require separate evidence)"
fi
windows_app=0
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if [ -n "${LOCALAPPDATA:-}" ] && [ -f "$(cygpath -u "$LOCALAPPDATA")/Programs/Antigravity/Antigravity.exe" ]; then windows_app=1; fi ;;
esac
if [ "$windows_app" -eq 1 ] || command -v agy >/dev/null 2>&1 || command -v antigravity >/dev/null 2>&1 || is_present "$ROOT/.agents"; then
  found=1
  sh "$DEFAULTS/capabilities.sh" antigravity || true
  echo "GUARDRAIL antigravity UNVERIFIED (review existing project rules, inherited permissions and preset; use setup --agent antigravity --plan)"
  echo "RUNTIME antigravity UNVERIFIED (verify direct file, command and sandbox behavior separately)"
fi
[ "$found" -ne 0 ] || echo "GUARDRAIL discovery UNVERIFIED (no recognized agent; agent-assisted fallback)"
if command -v git >/dev/null 2>&1; then
  echo "CAPABILITY git-pre-push AVAILABLE (local candidate; review actual hook chain)"
  if [ -d "$ROOT/.git" ] && [ ! -L "$ROOT/.git" ]; then
    compare_candidate "$ROOT/.git/hooks/pre-push" "$DEFAULTS/pre-push" "$ROOT/.git/hooks" git-default-pre-push
  else
    echo "GUARDRAIL git-pre-push UNVERIFIED (custom or absent Git directory)"
  fi
  echo "RUNTIME git-pre-push UNVERIFIED (effective hooksPath and remote branch rules require independent checks)"
fi
echo "RUNTIME independent-authority UNVERIFIED (external authority, live runtime and remote rules require verification)"
[ "$REQUIRE" -eq 0 ] || { echo "GUARDRAIL required runtime evidence is unavailable" >&2; exit 2; }
