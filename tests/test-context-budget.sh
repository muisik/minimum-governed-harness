#!/usr/bin/env sh
# ContextRail: TASK-0013
# Invariant: Context footprint measures exact selected records without printing their contents or claiming token counts.
set -eu
BASE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
SCRIPT="$BASE/template/scripts/measure-context.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/contextrail-context.XXXXXX")
trap 'rm -rf "$T"' EXIT HUP INT TERM
mkdir "$T/project-memory"
printf 'guide\n' > "$T/AGENTS.md"
printf 'system\n' > "$T/project-memory/SYSTEM.md"
printf 'board\n' > "$T/project-memory/BOARD.md"
printf 'old\n' > "$T/project-memory/HISTORY.md"
printf '\357\273\277# Notes\r\n## TASK-0001 - chosen\r\nbody\r\n### Detail\r\nx\r\n## TASK-0002 - other\r\nother\r\n## DEC-0001 - choice\r\nwhy' > "$T/project-memory/NOTES.md"
output=$(sh "$SCRIPT" --root "$T" --records TASK-0001,DEC-0001,TASK-0001)
for expected in 'BOOTSTRAP_BYTES 19' 'SELECTED_NOTES_BYTES 65' 'FULL_NOTES_BYTES 100' 'HISTORY_BYTES 4' 'TARGETED_CONTEXT_BYTES 84' 'FULL_CONTEXT_BYTES 123' 'DIFFERENCE_BYTES 39'; do
  printf '%s\n' "$output" | grep -Fx "$expected" >/dev/null || { echo "FAIL $expected"; exit 1; }
done
if printf '%s\n' "$output" | grep -Eq 'chosen|body|other'; then echo "FAIL context content leaked"; exit 1; fi
echo 'PASS exact record selection, normalization, deduplication and footprint'
output=$(sh "$SCRIPT" --root "$T")
printf '%s\n' "$output" | grep -Fx 'SELECTED_NOTES_BYTES 0' >/dev/null
for ids in TASK-9999 TASK-00010 TASK-0001,; do
  if sh "$SCRIPT" --root "$T" --records "$ids" > "$T/result" 2>&1; then echo "FAIL accepted $ids"; exit 1; fi
done
printf '\n## TASK-0001 - duplicate\n' >> "$T/project-memory/NOTES.md"
if sh "$SCRIPT" --root "$T" --records TASK-0001 > "$T/result" 2>&1; then echo 'FAIL duplicate record accepted'; exit 1; fi
grep -F 'missing or duplicate Notes record: TASK-0001' "$T/result" >/dev/null
echo 'PASS bootstrap-only, invalid/missing/duplicate record rejection'
