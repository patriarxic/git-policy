#!/bin/sh
# git-policy :: check: no-agent-trace
# Rule: no agent name / attribution in the commit message, and the author and
# committer identity must not be an agent.
# usage: no-agent-trace.sh <message-file>   (exit 0 = ok, 1 = reject)

file="$1"
[ -f "$file" ] || exit 0

here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$here/lib/agent-pattern.sh"

status=0
agent_scan "commit message" "$(grep -v '^#' "$file")" || status=1
agent_scan "author identity" "$(git var GIT_AUTHOR_IDENT 2>/dev/null)" || status=1
agent_scan "committer identity" "$(git var GIT_COMMITTER_IDENT 2>/dev/null)" || status=1

[ "$status" -eq 0 ] || { agent_rule_help; exit 1; }
exit 0
