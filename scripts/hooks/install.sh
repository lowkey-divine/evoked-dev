#!/bin/bash
# install.sh - point git at the tracked hooks in this directory.
#
# Run once per clone:
#
#     bash scripts/hooks/install.sh
#
# WHY THIS IS ONE LINE AND NOT A COPY LOOP
#
# The older fleet installer copied canonical hooks into .git/hooks/. That
# works and it has two failure modes this one does not: the copy drifts from
# the tracked original without saying so, and a hook added to the canonical
# directory is silently skipped unless somebody remembers to add it to the
# loop. Both happened. The pre-commit voice-discipline gate was absent from
# the loop from the day the installer was written, so it lived on exactly one
# disk and a fresh clone lost it with the next commit passing green.
#
# core.hooksPath makes the tracked files the live hooks. No copies, no drift,
# and a new hook added here is live on the next clone that runs this once.
#
# THE LIMIT, STATED RATHER THAN DISCOVERED LATER
#
# core.hooksPath lives in .git/config, which git does not track, and there is
# no way to make hooks travel with a clone on git alone. So a fresh clone has
# no gates until somebody runs this. That is a real hole and it is narrower
# than the one it replaces: before, the hooks could vanish from a working
# clone. Now they can only be absent from a clone nobody has set up yet.
#
# Found in the instrument census answering Thought 120.
# Doc: evoke-agents-backup/agents/governance/2026-11-28-instrument-census-coupled-or-unread.md

set -e
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "Error: not in a git repository" >&2; exit 1; }
cd "$ROOT"

git config core.hooksPath scripts/hooks
chmod +x scripts/hooks/* 2>/dev/null || true

echo "core.hooksPath set to scripts/hooks"
echo "Live hooks:"
for h in scripts/hooks/*; do
  case "$(basename "$h")" in install.sh) continue;; esac
  printf '  %-14s %s\n' "$(basename "$h")" "$([ -x "$h" ] && echo executable || echo 'NOT EXECUTABLE')"
done
