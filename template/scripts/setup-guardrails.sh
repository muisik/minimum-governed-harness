#!/usr/bin/env sh
# Distribution trace: development repository task 0012 (not a user-project task).
# Invariant: New candidate files are created only after approval of an unchanged plan; never overwrite existing settings.
set -eu
ROOT=; AGENT=; MODE=; APPROVAL=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) shift; [ "$#" -gt 0 ] || exit 2; ROOT=$1 ;;
    --agent) shift; [ "$#" -gt 0 ] || exit 2; AGENT=$1 ;;
    --plan) [ -z "$MODE" ] || exit 2; MODE=plan ;;
    --apply) [ -z "$MODE" ] || exit 2; shift; [ "$#" -gt 0 ] || exit 2; MODE=apply; APPROVAL=$1 ;;
    *) echo "ERROR invalid setup option" >&2; exit 2 ;;
  esac; shift
done
[ -n "$AGENT" ] && [ -n "$MODE" ] || { echo "Specify --agent and --plan or --apply PLAN_HASH"; exit 2; }
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
[ -n "$ROOT" ] || ROOT="$SCRIPT_DIR/.."
ROOT=$(CDPATH= cd -- "$ROOT" && pwd -P)
DEFAULTS="$SCRIPT_DIR/guardrails"
EXTRA_TARGET=; EXTRA_SOURCE=
case "$AGENT" in
  claude) DIR=.claude; TARGET=settings.json; SOURCE=claude-settings.json ;;
  codex) DIR=.codex; TARGET=config.toml; SOURCE=codex-config.toml; EXTRA_TARGET=rules/contextrail.rules; EXTRA_SOURCE=codex.rules ;;
  antigravity)
    echo "GUARDRAIL antigravity NATIVE_OPERATOR_PLAN (no automatic config mutation)"
    sh "$DEFAULTS/capabilities.sh" antigravity || true
    cat "$DEFAULTS/antigravity-plan.txt"; [ "$MODE" = plan ] || exit 2; exit 0 ;;
  *) echo "GUARDRAIL fallback: discover documented native controls, prepare diff, request user approval, verify canaries; unsupported stays UNVERIFIED"; [ "$MODE" = plan ] || exit 2; exit 0 ;;
esac
# Scope to selected project and reject links/non-directories.
safe_dir() { [ ! -L "$1" ] && { [ ! -e "$1" ] || [ -d "$1" ]; }; }
safe_dir "$ROOT/$DIR" || { echo "ERROR target directory unsafe"; exit 2; }
# No silent replacement of an existing local override, even with a matching shared candidate.
if [ "$AGENT" = claude ] && { [ -e "$ROOT/.claude/settings.local.json" ] || [ -L "$ROOT/.claude/settings.local.json" ]; }; then
  echo "GUARDRAIL fallback: existing local settings preserved"; [ "$MODE" = plan ] || exit 2; exit 0
fi
dest="$ROOT/$DIR/$TARGET"
if [ -e "$dest" ] || [ -L "$dest" ]; then
  if [ ! -L "$dest" ] && [ -f "$dest" ] && cmp -s "$dest" "$DEFAULTS/$SOURCE"; then
    echo "GUARDRAIL unchanged: candidate already exists (runtime UNVERIFIED)"
  else
    echo "GUARDRAIL fallback: existing configuration preserved; prepare a user-reviewed native merge"
  fi
  [ "$MODE" = plan ] || exit 2; exit 0
fi
if [ -n "$EXTRA_TARGET" ]; then
  extra="$ROOT/$DIR/$EXTRA_TARGET"
  safe_dir "$(dirname -- "$extra")" || { echo "ERROR secondary directory unsafe"; exit 2; }
  if [ -e "$extra" ] || [ -L "$extra" ]; then
    echo "GUARDRAIL fallback: existing rules preserved"; [ "$MODE" = plan ] || exit 2; exit 0
  fi
fi
if [ "$MODE" = apply ] && [ -n "${CI:-}" ]; then echo "ERROR setup disabled in CI"; exit 2; fi
if [ "$AGENT" = codex ]; then
  if ! sh "$DEFAULTS/capabilities.sh" codex probe; then
    echo "GUARDRAIL fallback: native candidate not installed; review applicable controls with operator"
    echo "GUARDRAIL codex fallback: review codex.rules separately, optional Git pre-push and AGENTS.md; no profile activated"
    [ "$MODE" = plan ] || exit 2; exit 0
  fi
fi
if [ "$AGENT" = claude ]; then sh "$DEFAULTS/capabilities.sh" claude || true; fi
hash_plan() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256
  else return 2; fi
}
file_hash() {
  digest=$(hash_plan < "$1") || return 2
  digest=${digest%% *}
  [ "${#digest}" -eq 64 ] || return 2
  printf '%s\n' "$digest"
}
source_hash=$(file_hash "$DEFAULTS/$SOURCE") || { echo "ERROR cannot prove candidate identity"; exit 2; }
if [ -n "$EXTRA_TARGET" ]; then
  extra_hash=$(file_hash "$DEFAULTS/$EXTRA_SOURCE") || { echo "ERROR cannot prove secondary identity"; exit 2; }
fi
plan() {
  printf 'ROOT %s\nAGENT %s\nCREATE %s/%s\nSHA256 %s\n' "$ROOT" "$AGENT" "$DIR" "$TARGET" "$source_hash"
  cat "$DEFAULTS/$SOURCE"
  if [ -n "$EXTRA_TARGET" ]; then printf '\nCREATE %s/%s\nSHA256 %s\n' "$DIR" "$EXTRA_TARGET" "$extra_hash"; cat "$DEFAULTS/$EXTRA_SOURCE"; fi
}
PLAN=$(plan)
[ "$(file_hash "$DEFAULTS/$SOURCE")" = "$source_hash" ] || { echo "ERROR candidate changed during planning"; exit 2; }
if [ -n "$EXTRA_TARGET" ]; then
  [ "$(file_hash "$DEFAULTS/$EXTRA_SOURCE")" = "$extra_hash" ] || { echo "ERROR secondary source changed during planning"; exit 2; }
fi
HASH=$(printf '%s\n' "$PLAN" | hash_plan | awk '{print $1}')
[ "${#HASH}" -eq 64 ] || { echo "ERROR cannot prove plan identity; use agent-assisted setup"; exit 2; }
if [ "$MODE" = plan ]; then
  printf '%s\nPLAN_HASH %s\n' "$PLAN" "$HASH"
  echo "Review candidate and installed version; approval must be obtained from a human. Never trust/activate automatically."
  exit 0
fi
[ "$APPROVAL" = "$HASH" ] || { echo "ERROR plan changed or approval hash incorrect"; exit 2; }
# The flag is not an authority boundary; require actual user approval outside the script.
# Publish each new file by an atomic no-overwrite hard link from a private same-directory temp file.
# If the second file fails, leave the first in place and report partial; rerun via agent-assisted review.
create_new() (
  umask 077
  target=$1; source=$2; expected_hash=$3; folder=$(dirname -- "$target")
  safe_dir "$folder" || exit 2
  mkdir -p -- "$folder"
  safe_dir "$folder" || exit 2
  tmp=$(mktemp "$folder/.contextrail-plan.XXXXXX")
  trap 'rm -f -- "$tmp"' EXIT HUP INT TERM
  cat "$source" > "$tmp"
  [ "$(file_hash "$tmp")" = "$expected_hash" ] || exit 2
  # link refuses pre-existing file; do not overwrite or silently follow existing paths.
  # ln to a directory can place a file inside it, so precheck and verify exact destination.
  [ ! -e "$target" ] && [ ! -L "$target" ] || exit 2
  ln "$tmp" "$target" || exit 2
  [ -f "$target" ] && [ ! -L "$target" ] && [ "$(file_hash "$target")" = "$expected_hash" ] || exit 2
)
create_new "$dest" "$DEFAULTS/$SOURCE" "$source_hash" || { echo "ERROR candidate install failed or partial; review files"; exit 2; }
if [ "$AGENT" = codex ]; then
  create_new "$extra" "$DEFAULTS/$EXTRA_SOURCE" "$extra_hash" || { echo "ERROR partial installation: config created, rules not installed; review manually"; exit 2; }
fi
echo "GUARDRAIL candidate installed; runtime trust and external authority UNVERIFIED. Restart/review and run live tests."
