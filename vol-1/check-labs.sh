#!/usr/bin/env bash
# Run every Vol. 1 lab check that works offline, with no model or token,
# against the reference solutions. CI runs this; you can run it locally
# from any directory with Node.js 22.18 or newer.
set -euo pipefail

vol1="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

step() { printf '\n== %s\n' "$1"; }

step "ch01: baseline tests"
(cd "$vol1/ch01-the-new-programming" && node --test baseline.test.mts)

step "ch02: summarize the recorded run"
(cd "$vol1/ch02-how-llms-behave" &&
  node summarize.mts recorded/qwen2.5-coder-0.5b.jsonl >/dev/null)

step "ch04: replay the bounded session"
(cd "$vol1/ch04-agent-toolkit/exercise-02-run-a-session" && node replay.mts)

step "ch08: incident and characterization tests (solution)"
(cd "$vol1/ch08-debugging-refactoring-legacy-code" &&
  node --test verification/search.test.mts)

step "ch09: security tests (solution)"
(cd "$vol1/ch09-securing-ai-assisted-development" &&
  node --test verification/security.test.mts)

step "ch10: joined handoff tests outside UTC (solution)"
ch10="$vol1/ch10-multi-agent-and-background-workflows"
cp -R "$ch10/starter" "$scratch/ch10"
cp "$ch10"/solution/src/*.mts "$scratch/ch10/src/"
(cd "$scratch/ch10" && TZ=America/Los_Angeles node --test test/handoff.test.mts)

step "ch11: canary and rollback tests"
(cd "$vol1/ch11-ai-in-the-delivery-pipeline" && node --test lab/canary.test.mts)

step "ch12: pilot report tests and replay (solution)"
(cd "$vol1/ch12-team-adoption-measurement-and-career" &&
  node --test report.test.mts && node solution/replay.mts >/dev/null)

printf '\nAll Vol. 1 offline lab checks passed.\n'
