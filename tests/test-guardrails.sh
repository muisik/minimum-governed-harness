#!/usr/bin/env sh
# ContextRail: TASK-0012
# Invariant: Candidate setup and audit never claim runtime enforcement or overwrite existing config.
set -eu
BASE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
S="$BASE/template/scripts"
T=$(mktemp -d "${TMPDIR:-/tmp}/contextrail-guardrails.XXXXXX")
trap 'rm -rf "$T"' EXIT HUP INT TERM
unset CI || true
mkdir "$T/mock-bin"
cat > "$T/mock-bin/codex" <<'EOF'
#!/usr/bin/env sh
if [ "$1" = --version ]; then echo "codex-cli 0.180.0"; exit 0; fi
if [ "$CONTEXTRAIL_FIXTURE_PROBE" = unsupported ]; then
  echo "Restricted read-only access requires the elevated Windows sandbox backend" >&2
  exit 1
fi
echo CONTEXTRAIL_PROBE_OK
EOF
cat > "$T/mock-bin/codex.cmd" <<'EOF'
@echo off
if "%~1"=="--version" (
  echo codex-cli 0.180.0
  exit /b 0
)
if "%CONTEXTRAIL_FIXTURE_PROBE%"=="unsupported" (
  echo Restricted read-only access requires the elevated Windows sandbox backend 1>&2
  exit /b 1
)
echo CONTEXTRAIL_PROBE_OK
exit /b 0
EOF
cat > "$T/mock-bin/agy" <<'EOF'
#!/usr/bin/env sh
echo agy 1.5.22
EOF
printf '@echo off\r\necho agy 1.5.22\r\nexit /b 0\r\n' > "$T/mock-bin/agy.cmd"
chmod +x "$T/mock-bin/codex" "$T/mock-bin/agy"
PATH="$T/mock-bin:$PATH"; export PATH
CONTEXTRAIL_FIXTURE_PROBE=available; export CONTEXTRAIL_FIXTURE_PROBE
N=0
pass() { N=$((N+1)); printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1" >&2; exit 1; }
expect_failure() { if "$@" > "$T/result" 2>&1; then fail "expected failure: $*"; fi; }
assert_text() { grep -F "$2" "$1" >/dev/null || fail "missing '$2'"; }
plan_hash() { sh "$S/setup-guardrails.sh" --root "$1" --agent "$2" --plan | awk '/^PLAN_HASH / { print $2 }'; }
mkdir "$T/project with spaces"
R="$T/project with spaces"
hash=$(plan_hash "$R" claude)
[ "${#hash}" = 64 ] && [ ! -e "$R/.claude" ] || fail "plan side effects"
pass "Claude read-only plan with spaces"
expect_failure sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply incorrect
[ ! -e "$R/.claude" ] || fail "invalid plan mutated project"
pass "incorrect approval refused"
mkdir "$T/byte-identity"
cp -R "$S" "$T/byte-scripts"
byte_setup="$T/byte-scripts/setup-guardrails.sh"
byte_hash=$(sh "$byte_setup" --root "$T/byte-identity" --agent claude --plan | awk '/^PLAN_HASH / { print $2 }')
[ "${#byte_hash}" -eq 64 ] || fail "byte plan hash missing"
printf '\n' >> "$T/byte-scripts/guardrails/claude-settings.json"
expect_failure sh "$byte_setup" --root "$T/byte-identity" --agent claude --apply "$byte_hash"
assert_text "$T/result" "plan changed or approval hash incorrect"
[ ! -e "$T/byte-identity/.claude" ] || fail "stale byte approval mutated project"
pass "approval binds exact candidate bytes"
hash2=$(plan_hash "$R" claude)
[ "$hash" = "$hash2" ] || fail "non-deterministic plan"
pass "deterministic plan fingerprint"
expect_failure env CI=true sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply "$hash"
[ ! -e "$R/.claude" ] || fail "CI mutated project"
pass "CI install refused"
sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply "$hash" > "$T/result"
cmp "$R/.claude/settings.json" "$S/guardrails/claude-settings.json" || fail "wrong candidate"
assert_text "$T/result" "UNVERIFIED"
pass "approved Claude candidate creation"
sh "$S/check-guardrails.sh" --root "$R" > "$T/result"
assert_text "$T/result" "claude CONFIGURED"
assert_text "$T/result" "UNVERIFIED"
pass "configured is not runtime verified"
expect_failure sh "$S/check-guardrails.sh" --root "$R" --require-guardrails
assert_text "$T/result" "required runtime evidence is unavailable"
pass "required enforcement fails without evidence"
expect_failure sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply "$hash"
cmp "$R/.claude/settings.json" "$S/guardrails/claude-settings.json" || fail "repeat corrupted candidate"
pass "repeat refuses overwrite"
printf '{"custom":"dummy-sensitive-data"}\n' > "$R/.claude/settings.json"
cp "$R/.claude/settings.json" "$T/expected"
sh "$S/setup-guardrails.sh" --root "$R" --agent claude --plan > "$T/result"
assert_text "$T/result" "existing configuration preserved"
if grep -F 'dummy-sensitive-data' "$T/result"; then fail "secret/config leak"; fi
expect_failure sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply "$hash"
cmp "$T/expected" "$R/.claude/settings.json" || fail "custom configuration overwritten"
sh "$S/check-guardrails.sh" --root "$R" > "$T/result"
assert_text "$T/result" "claude UNVERIFIED"
if grep -F 'dummy-sensitive-data' "$T/result"; then fail "config leak"; fi
pass "custom config preserved and not printed"
cp "$S/guardrails/claude-settings.json" "$R/.claude/settings.json"
printf '{}\n' > "$R/.claude/settings.local.json"
sh "$S/check-guardrails.sh" --root "$R" > "$T/result"
assert_text "$T/result" "claude-local-override UNVERIFIED"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) assert_text "$T/result" "claude-sandbox UNSUPPORTED" ;;
  *) assert_text "$T/result" "claude-sandbox UNVERIFIED" ;;
esac
sh "$S/setup-guardrails.sh" --root "$R" --agent claude --plan > "$T/result"
assert_text "$T/result" "existing local settings preserved"
if grep -F 'PLAN_HASH ' "$T/result" >/dev/null; then fail "override offered approval"; fi
expect_failure sh "$S/setup-guardrails.sh" --root "$R" --agent claude --apply "$hash"
pass "Claude sandbox boundary and existing local override reported"
mkdir "$T/codex"
hash=$(plan_hash "$T/codex" codex)
[ "${#hash}" = 64 ] && [ ! -e "$T/codex/.codex" ] || fail "Codex plan"
sh "$S/setup-guardrails.sh" --root "$T/codex" --agent codex --apply "$hash" > "$T/result"
cmp "$T/codex/.codex/config.toml" "$S/guardrails/codex-config.toml"
cmp "$T/codex/.codex/rules/contextrail.rules" "$S/guardrails/codex.rules"
if grep -Eq '^[[:space:]]*approval_policy[[:space:]]*=' "$T/codex/.codex/config.toml"; then fail "candidate overrides operator approval policy"; fi
sh "$S/check-guardrails.sh" --root "$T/codex" > "$T/result"
assert_text "$T/result" "codex CONFIGURED"
assert_text "$T/result" "codex-rules CONFIGURED"
pass "Codex candidate and rules created, audit detects both"
mkdir "$T/unsupported"
hash=$(plan_hash "$T/unsupported" codex)
CONTEXTRAIL_FIXTURE_PROBE=unsupported
sh "$S/setup-guardrails.sh" --root "$T/unsupported" --agent codex --plan > "$T/result"
assert_text "$T/result" "native candidate not installed"
if grep -F 'PLAN_HASH ' "$T/result" >/dev/null; then fail "unsupported plan offered approval"; fi
expect_failure sh "$S/setup-guardrails.sh" --root "$T/unsupported" --agent codex --apply "$hash"
[ ! -e "$T/unsupported/.codex" ] || fail "unsupported install mutated project"
sh "$S/check-guardrails.sh" --root "$T/unsupported" --probe-capabilities > "$T/result"
assert_text "$T/result" "RUNTIME codex UNVERIFIED"
CONTEXTRAIL_FIXTURE_PROBE=available
pass "unavailable capability blocks setup and audit stays advisory"
mkdir -p "$T/conflict/.codex/rules"
printf '# customer rule\n' > "$T/conflict/.codex/rules/contextrail.rules"
sh "$S/setup-guardrails.sh" --root "$T/conflict" --agent codex --plan > "$T/result"
assert_text "$T/result" "existing rules preserved"
[ ! -e "$T/conflict/.codex/config.toml" ] || fail "conflict changed project"
pass "existing rules conflict preserved"
mkdir -p "$T/override/.claude"
printf '{}\n' > "$T/override/.claude/settings.local.json"
sh "$S/setup-guardrails.sh" --root "$T/override" --agent claude --plan > "$T/result"
assert_text "$T/result" "existing local settings preserved"
[ ! -e "$T/override/.claude/settings.json" ] || fail "local override clobbered"
pass "existing local override blocks automatic generation"
mkdir "$T/linked" "$T/outside"
if ln -s "$T/outside" "$T/linked/.claude" 2>"$T/symlink-error" && [ -L "$T/linked/.claude" ]; then
  expect_failure sh "$S/setup-guardrails.sh" --root "$T/linked" --agent claude --plan
  [ ! -e "$T/outside/settings.json" ] || fail "external config written"
  sh "$S/check-guardrails.sh" --root "$T/linked" > "$T/result"
  assert_text "$T/result" "linked configuration"
  pass "symlinked agent configuration rejected"
else
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) echo "SKIP symlink fixture (native symlink unavailable on this Windows host)" ;;
    *) fail "could not create symbolic link fixture" ;;
  esac
fi
mkdir "$T/operator"; sh "$S/setup-guardrails.sh" --root "$T/operator" --agent antigravity --plan > "$T/result"
assert_text "$T/result" "NATIVE_OPERATOR_PLAN"
if grep -F 'PLAN_HASH ' "$T/result" >/dev/null; then fail "operator plan offered automatic installation"; fi
[ ! -e "$T/operator/.agents" ] || fail "Antigravity plan wrote config"
expect_failure sh "$S/setup-guardrails.sh" --root "$T/operator" --agent antigravity --apply arbitrary
pass "Antigravity native operator plan never mutates"
mkdir "$T/operator/.agents"
printf '{"custom":"dummy-sensitive-data"}\n' > "$T/operator/.agents/hooks.json"
cp "$T/operator/.agents/hooks.json" "$T/expected"
sh "$S/setup-guardrails.sh" --root "$T/operator" --agent antigravity --plan > "$T/result"
assert_text "$T/result" "NATIVE_OPERATOR_PLAN"
if grep -F 'PLAN_HASH ' "$T/result" >/dev/null || grep -F 'dummy-sensitive-data' "$T/result" >/dev/null; then fail "operator plan offered mutation or exposed configuration"; fi
expect_failure sh "$S/setup-guardrails.sh" --root "$T/operator" --agent antigravity --apply arbitrary
sh "$S/check-guardrails.sh" --root "$T/operator" > "$T/result"
assert_text "$T/result" "antigravity UNVERIFIED"
if grep -F 'dummy-sensitive-data' "$T/result" >/dev/null; then fail "configuration exposed"; fi
cmp "$T/expected" "$T/operator/.agents/hooks.json" || fail "existing Antigravity configuration changed"
[ "$(find "$T/operator/.agents" -type f | wc -l | tr -d ' ')" = 1 ] || fail "Antigravity executable configuration created"
pass "Antigravity existing settings preserved with advisory review"
sh "$S/setup-guardrails.sh" --root "$T/operator" --agent unknown --plan > "$T/result"
assert_text "$T/result" "fallback"
expect_failure sh "$S/setup-guardrails.sh" --root "$T/operator" --agent unknown --apply arbitrary
pass "unknown agent fallback never mutates"
mkdir "$T/trace"
cp -R "$BASE/template/project-memory" "$T/trace/"
cp "$BASE/template/.contextrail-version" "$T/trace/"
printf '%s: TASK-9998 dummy\n' ContextRail > "$T/trace/.env"
printf '%s: TASK-9999 dummy\n' ContextRail > "$T/trace/credential.pem"
printf '%s: TASK-9999 dummy\n' ContextRail > "$T/trace/id_rsa"
printf '%s: TASK-9999 dummy\n' ContextRail > "$T/trace/.ENV.UPPER"
printf '%s: TASK-9999 dummy\n' ContextRail > "$T/trace/uppercase.PEM"
sh "$S/validate-linux.sh" --root "$T/trace" --strict > "$T/result" 2>&1 || { cat "$T/result"; fail "secret files scanned"; }
if grep -E '^(CAPABILITY|GUARDRAIL) ' "$T/result" >/dev/null; then fail "normal validation invoked guardrail audit"; fi
pass "trace validation skips known sensitive file paths"
expect_failure sh "$S/validate-linux.sh" --root "$T/trace" --strict --require-guardrails
assert_text "$T/result" "required runtime evidence is unavailable"
pass "canonical guardrail audit remains explicit and fail-closed"
printf '%s: TASK-9998 dummy\n' ContextRail > "$T/trace/source.txt.py"
expect_failure sh "$S/validate-linux.sh" --root "$T/trace" --strict
assert_text "$T/result" "source.txt.py:1 references TASK-9998"
pass "ordinary source trace validation still detects orphan"
# Actual Git hook integration against an isolated local bare repository.
git init -q --bare "$T/remote.git"
git init -q "$T/work"
git -C "$T/work" symbolic-ref HEAD refs/heads/main
git -C "$T/work" config user.name Fixture
git -C "$T/work" config user.email fixture@example.invalid
git -C "$T/work" config commit.gpgsign false
git -C "$T/work" config core.hooksPath "$S/guardrails"
git -C "$T/work" remote add fixture "$T/remote.git"
printf 'first\n' > "$T/work/file"
git -C "$T/work" add file
git -C "$T/work" commit -qm first
first=$(git -C "$T/work" rev-parse HEAD)
git -C "$T/work" push -q fixture main
pass "actual local Git hook allows protected branch creation"
printf 'second\n' >> "$T/work/file"
git -C "$T/work" commit -qam second
git -C "$T/work" push -q fixture main
second=$(git -C "$T/work" rev-parse HEAD)
pass "actual local Git hook allows fast-forward"
git -C "$T/work" checkout -q --detach "$first"
printf 'alternative\n' >> "$T/work/file"
git -C "$T/work" commit -qam alternative
expect_failure git -C "$T/work" push --force fixture HEAD:refs/heads/main
assert_text "$T/result" "protected branch non-fast-forward update blocked"
[ "$(git --git-dir="$T/remote.git" rev-parse refs/heads/main)" = "$second" ] || fail "remote main changed"
pass "actual local Git hook rejects non-fast-forward force-push"
expect_failure git -C "$T/work" push --force-with-lease="refs/heads/main:$second" fixture HEAD:refs/heads/main
assert_text "$T/result" "protected branch non-fast-forward update blocked"
[ "$(git --git-dir="$T/remote.git" rev-parse refs/heads/main)" = "$second" ] || fail "remote main changed"
pass "actual local Git hook rejects force-with-lease rewrite"
expect_failure git -C "$T/work" push fixture :refs/heads/main
assert_text "$T/result" "protected branch deletion blocked"
pass "actual local Git hook rejects protected branch deletion"
git -C "$T/work" push -q fixture HEAD:refs/heads/feature
pass "actual local Git hook permits ordinary feature push"
printf 'PASS %s guardrail regression scenarios\n' "$N"
