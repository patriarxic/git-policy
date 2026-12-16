#!/bin/sh
# git-policy :: shared pattern - anything that marks work as agent-made.
# Sourced by checks/no-agent-trace.sh and ci/check-agent-trace.sh.
# Matches whole words only (so "claudette" is fine, "claude-code" is not).
AGENT_RE='(^|[^a-z0-9])(co-authored-by|generated (with|by)|claude|anthropic|copilot|codex|chatgpt|openai|gemini|aider|devin|cursor agent)([^a-z0-9]|$)'

# agent_scan <label> <text>  - prints a rejection and returns 1 on a match
agent_scan() {
  [ -n "$2" ] || return 0
  if printf '%s' "$2" | grep -Eiq "$AGENT_RE"; then
    printf 'no-agent-trace: REJECTED - agent trace in %s:\n  %s\n' "$1" "$(printf '%s' "$2" | head -c 200)" >&2
    return 1
  fi
  return 0
}

agent_rule_help() {
  cat >&2 <<'EOF'
  Agents work in the user's name. Never put an agent's name, a
  Co-authored-by / "Generated with" line, or a session link in commits,
  branches, tags, PR titles or bodies, issues, comments or releases -
  and never set an agent as author or committer.
EOF
}
