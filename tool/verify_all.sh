#!/usr/bin/env bash
#
# verify_all.sh — one command for the lean gate list.
#
# ## WHY THIS EXISTS
#
# The lean gate list from §7:
#
#     dart format --output=none --set-exit-if-changed lib test tool
#     dart analyze --fatal-infos --fatal-warnings
#     tool/verify_purity.sh
#     tool/gates/orphan_widget_check.py
#     flutter test
#     tool/verify_linux_build.sh                                # the app REALLY builds
#
# All six are manual, so all six are optional. This runs them in one go.
#
# ## GATES RUN IN COST ORDER, AND THAT ORDER IS THE DESIGN
#
# Measured on this machine (the numbers are in the gate headers below):
#
#     format   2.1s   analyze 5.4s   purity 1.3s   orphan  0.8s
#     test    ~60s    linux build: minutes, and it wipes build/
#
# The cheap gates run first, so a formatting or lint error fails in under ten
# seconds instead of after the minute the test suite takes. The one gate that
# destroys build/ output is opt-in behind --with-build, because it is the only
# one that mutates the tree rather than reading it.
#
# ## THE THREE OUTCOMES, AND WHY THERE ARE THREE
#
#   ok      the gate ran and passed
#   FAIL    the gate ran and found something
#   FATAL   the gate COULD NOT RUN
#
# FATAL is not a flavour of ok, and it is the whole reason this file exists in
# the shape it does. Recorded decision 142 records `verify_linux_build.sh`
# reporting three false greens in a row and then, once fixed, shipping an
# *unreachable* assertion — the timestamp check ran after the step that relinked
# the bundle, so it could never fail. `verify_purity.sh` already distinguishes
# "found nothing" from "could not look", and the same distinction is kept here.
#
# A missing `rg`, a `flutter` that has vanished, an unreadable baseline: all
# FATAL, exit 2, never counted as a pass. A gate that cannot run is the worst
# outcome available, because it is indistinguishable from a pass to anything
# reading the exit code alone.
#
## USAGE
#
#     tool/verify_all.sh                    # the six fast gates
#     tool/verify_all.sh --with-build       # + the Linux build gate
#
# Exit:  0 all gates clean
#        1 at least one gate failed
#        2 a gate could not run

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 2

WITH_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --with-build) WITH_BUILD=1 ;;
    -h|--help) sed -n '/^# USAGE/,/^# Exit/p' "$0"; exit 0 ;;
    *) printf 'Unknown flag: %s (try --help)\n' "$arg" >&2; exit 2 ;;
  esac
done

if [[ -t 1 ]]; then
  R=$'\033[31m'; G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; B=$'\033[1m'; N=$'\033[0m'
else
  R=''; G=''; Y=''; C=''; B=''; N=''
fi

failed=0
fatal=0
declare -a RESULTS=()

# --- gate bookkeeping -------------------------------------------------------
pass() { printf '  %s%-6s%s %s\n' "$G" "ok" "$N" "$1"; RESULTS+=("ok|$1"); }
fail() { printf '  %s%-6s%s %s\n' "$R" "FAIL" "$N" "$1"; RESULTS+=("FAIL|$1"); failed=$((failed+1)); }
fatal() {
  printf '  %s%-6s%s %s\n' "$R" "FATAL" "$N" "$1"
  RESULTS+=("FATAL|$1"); fatal=$((fatal+1))
}

# --- preflight ---------------------------------------------------------------
# A missing tool must be FATAL before any gate runs, not discovered halfway
# through as a confusing failure of whichever gate happened to need it.
printf '%sGate preflight%s\n' "$B" "$N"
for tool in dart flutter rg; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    fatal "preflight: '$tool' is not on PATH — no gate that needs it was run"
  fi
done
# `rg` exists but might be unable to match, which turns every scan into a silent
# pass. Prove it works by matching a string piped in on stdin — no fixture file
# to keep in sync. This is verify_purity.sh's own probe.
if command -v rg >/dev/null 2>&1; then
  if ! printf 'verify_all_probe\n' | rg --quiet '^verify_all_probe$' -; then
    fatal 'preflight: rg cannot match a known string — its gates would pass vacuously'
  fi
fi
[[ -d lib ]] || fatal "preflight: no lib/ under $ROOT"

if [[ $fatal -gt 0 ]]; then
  printf '\n%sFATAL%s — preflight failed, no gate was run.\n' "$R" "$N"
  exit 2
fi
printf '  %s%-6s%s dart, flutter, rg present; rg can match\n\n' "$G" "ok" "$N"

# --- 1. format ---------------------------------------------------------------
printf '%s1. format%s\n' "$B" "$N"
if out=$(dart format --output=none --set-exit-if-changed lib test tool 2>&1); then
  pass "dart format — $(printf '%s' "$out" | grep -oE 'Formatted [0-9]+ files' | tail -1)"
else
  fail "dart format — not formatted (run: dart format lib test tool)"
fi

# --- 2. analyze --------------------------------------------------------------
printf '\n%s2. analyze%s\n' "$B" "$N"
if out=$(dart analyze --fatal-infos --fatal-warnings 2>&1); then
  pass "dart analyze — $(printf '%s' "$out" | tail -1)"
else
  n=$(printf '%s' "$out" | grep -cE '^\s*(error|warning|info) - ')
  fail "dart analyze — $n issue(s); first: $(printf '%s' "$out" | grep -E '^\s*(error|warning|info) - ' | head -1 | sed 's/^ *//')"
fi

# --- 3. purity ---------------------------------------------------------------
printf '\n%s3. architecture gates%s\n' "$B" "$N"
if out=$(tool/verify_purity.sh 2>&1); then
  pass "verify_purity.sh — $(printf '%s' "$out" | grep -E 'PASSED' | tail -1 | sed 's/\x1b\[[0-9;]*m//g')"
else
  rc=$?
  if [[ $rc -eq 2 ]]; then
    fatal "verify_purity.sh — a gate could not run: $(printf '%s' "$out" | grep -i FATAL | head -1)"
  else
    fail "verify_purity.sh — $(printf '%s' "$out" | grep -c 'VIOLATION') violation(s)"
  fi
fi

# --- 4. orphan widget check --------------------------------------------------
# Every widget under lib/ is reachable from a page (decision 144:
# LeaderboardCard was built, DI-wired, given a 5-surface overflow
# matrix and a 21-test suite, and no page instantiated it).
printf '\n%s4. widget reachability%s\n' "$B" "$N"
script="tool/gates/orphan_widget_check.py"
if [[ ! -f "$script" ]]; then
  fatal "orphan_widget_check — $script not found"
elif out=$(python3 "$script" 2>&1); then
  pass "orphan_widget_check — $(printf '%s' "$out" | grep -E 'PASSED' | tail -1 | sed 's/\x1b\[[0-9;]*m//g')"
else
  rc=$?
  if [[ $rc -eq 2 ]]; then
    fatal "orphan_widget_check — could not run: $(printf '%s' "$out" | grep -i fatal | head -1)"
  else
    fail "orphan_widget_check — $(printf '%s' "$out" | grep -E '^\s+(ORPHAN)' | head -3 | tr '\n' ';')"
  fi
fi

# --- 5. test -----------------------------------------------------------------
# Exit-code only: the suite passes or it doesn't. No summary parsing,
# no coverage, no test-count floor — those were the source of the
# false-green ADR-0020 and the github-reporter flakiness.
printf '\n%s5. test suite%s\n' "$B" "$N"
if out=$(flutter test 2>&1); then
  pass "flutter test — all tests passed"
else
  fail "flutter test — $(printf '%s' "$out" | grep -oE '\+[0-9]+ -[0-9]+' | tail -1)"
fi

# --- 6. linux build (opt-in) -------------------------------------------------
if [[ $WITH_BUILD -eq 1 ]]; then
  printf '\n%s6. linux build%s\n' "$B" "$N"
  printf '         %s\n' "this wipes build/linux/x64/{debug,release} and rebuilds — it is slow by design"
  if out=$(tool/verify_linux_build.sh 2>&1); then
    pass "verify_linux_build.sh — $(printf '%s' "$out" | grep -iE '^\s*(PASS|OK)' | tail -1 | sed 's/\x1b\[[0-9;]*m//g' || echo 'clean')"
  else
    rc=$?
    if [[ $rc -eq 2 ]]; then
      fatal "verify_linux_build.sh could not run: $(printf '%s' "$out" | grep -i 'FAIL\|FATAL' | head -1)"
    else
      fail "verify_linux_build.sh — $(printf '%s' "$out" | grep -i 'FAIL' | head -1)"
    fi
  fi
else
  printf '\n%s6. linux build%s  %sskipped (--with-build to run; it wipes and rebuilds)%s\n' "$B" "$N" "$Y" "$N"
fi

# --- summary -----------------------------------------------------------------
printf '\n'
printf '%sSummary%s\n' "$B" "$N"
for r in "${RESULTS[@]}"; do
  case "${r%%|*}" in
    ok)    printf '  %sok%s    %s\n'    "$G" "$N" "${r#*|}" ;;
    FAIL)  printf '  %sFAIL%s  %s\n'  "$R" "$N" "${r#*|}" ;;
    FATAL) printf '  %sFATAL%s %s\n' "$R" "$N" "${r#*|}" ;;
  esac
done

printf '\n'
if [[ $fatal -gt 0 ]]; then
  printf '%sFATAL%s — %d gate(s) could not run. A gate that could not run is NOT a pass.\n' "$R" "$N" "$fatal"
  exit 2
fi
if [[ $failed -gt 0 ]]; then
  printf '%sFAILED%s — %d violation(s).\n' "$R" "$N" "$failed"
  exit 1
fi
printf '%sPASSED%s — every gate that ran was clean.\n' "$G" "$N"
exit 0