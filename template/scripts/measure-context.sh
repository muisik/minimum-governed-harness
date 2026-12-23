#!/usr/bin/env sh
# Read-only context footprint. Text bytes are not provider token counts.
set -eu
ROOT=; RECORDS=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) shift; [ "$#" -gt 0 ] || exit 2; ROOT=$1 ;;
    --records) shift; [ "$#" -gt 0 ] || exit 2; RECORDS=$1 ;;
    *) echo "ERROR unknown context measurement option: $1" >&2; exit 2 ;;
  esac
  shift
done
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
[ -n "$ROOT" ] || ROOT="$HERE/.."
ROOT=$(CDPATH= cd -- "$ROOT" && pwd -P)
MEMORY="$ROOT/project-memory"
set -- "$ROOT/AGENTS.md" "$MEMORY/SYSTEM.md" "$MEMORY/BOARD.md" "$MEMORY/NOTES.md" "$MEMORY/HISTORY.md"
for file do
  [ -f "$file" ] && [ -r "$file" ] || { echo "ERROR missing or unreadable context file: $file" >&2; exit 2; }
done

# Count UTF-8 bytes after normalizing BOM and line endings; each logical line has one LF.
# Match only exact second-level Notes headings, and count each requested record once.
LC_ALL=C awk -v records="$RECORDS" '
  BEGIN {
    if (records != "") {
      n = split(records, ids, ",")
      for (i = 1; i <= n; i++) {
        if (ids[i] !~ /^(TASK|DEC|REQ|RISK)-[0-9][0-9][0-9][0-9]$/) {
          print "ERROR invalid context record ID" > "/dev/stderr"; invalid = 1; exit 2
        }
        wanted[ids[i]] = 1
      }
    }
  }
  {
    if (FNR == 1) sub(/^\357\273\277/, "")
    sub(/\r$/, "")
    bytes = length($0) + 1
    if (FILENAME == ARGV[4]) {
      notes += bytes
      if ($0 ~ /^## /) {
        selected = ($2 in wanted)
        if (selected) seen[$2]++
      }
      if (selected) chosen += bytes
    } else if (FILENAME == ARGV[5]) history += bytes
    else bootstrap += bytes
  }
  END {
    if (invalid) exit 2
    for (id in wanted) {
      if (seen[id] != 1) { print "ERROR missing or duplicate Notes record: " id > "/dev/stderr"; invalid = 1 }
    }
    if (invalid) exit 2
    print "METRIC UTF-8 bytes (normalized line endings; provider tokens reported separately)"
    printf "BOOTSTRAP_BYTES %d\nSELECTED_NOTES_BYTES %d\nFULL_NOTES_BYTES %d\nHISTORY_BYTES %d\n", bootstrap, chosen, notes, history
    printf "TARGETED_CONTEXT_BYTES %d\nFULL_CONTEXT_BYTES %d\nDIFFERENCE_BYTES %d\n", bootstrap + chosen, bootstrap + notes + history, notes + history - chosen
  }
' "$@"
