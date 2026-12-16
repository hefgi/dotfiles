#!/usr/bin/env bash
# Restore global agent skills from the skills.sh lock file.
# `npx skills install` only restores project lock files, so this replays
# `npx skills add` for every skill listed in the global lock.
set -euo pipefail

LOCK="${1:-$(cd "$(dirname "$0")/.." && pwd)/.agents/.skill-lock.json}"
command -v jq >/dev/null || { echo "jq is required (brew install jq)"; exit 1; }

# Link skills to the same agents as on the machine the lock came from.
read -r -a AGENTS <<<"$(jq -r '.lastSelectedAgents // ["claude-code","pi"] | join(" ")' "$LOCK")"

# One `skills add` per source repo, with all of that repo's skills.
jq -r '.skills | to_entries | group_by(.value.source)[]
       | [.[0].value.source] + map(.key) | @tsv' "$LOCK" |
while IFS=$'\t' read -r source skills; do
  echo "==> $source: $skills"
  # shellcheck disable=SC2086
  npx -y skills add "$source" --skill $skills -g -y -a "${AGENTS[@]}" </dev/null
done
