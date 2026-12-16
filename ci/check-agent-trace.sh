#!/bin/sh
# git-policy CI/pre-push helper - agent traces beyond the commit message.
# usage: check-agent-trace.sh [git-log range args...]
# env (all optional): REF_NAME  branch or tag name
#                     PR_TITLE  PR_BODY  pull request text
#                     MAX       max commits to scan (default 200)
# Scans ref name, PR title/body, and for every commit in the range the
# author/committer name+email and the full message.

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$here/lib/agent-pattern.sh"
status=0

agent_scan "branch/tag name" "$REF_NAME" || status=1
agent_scan "PR title" "$PR_TITLE" || status=1
agent_scan "PR description" "$PR_BODY" || status=1

if [ "$#" -gt 0 ]; then
  list=$(mktemp)
  git log --no-merges --format=%H -n "${MAX:-200}" "$@" > "$list" 2>/dev/null || {
    echo "no-agent-trace: git log failed for range: $*" >&2
    rm -f "$list"
    exit 1
  }
  for sha in $(cat "$list"); do
    short=$(printf '%s' "$sha" | cut -c1-7)
    agent_scan "commit $short (author/committer)" "$(git log -1 --format='%an <%ae> %cn <%ce>' "$sha")" || status=1
    agent_scan "commit $short (message)" "$(git log -1 --format=%B "$sha")" || status=1
  done
  rm -f "$list"
fi

if [ "$status" -ne 0 ]; then
  agent_rule_help
  exit 1
fi
echo "no-agent-trace: clean."
exit 0
