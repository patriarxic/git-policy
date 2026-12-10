#!/bin/sh
# git-policy :: check: commit-message
# Rule: the commit message is EXACTLY one line:  type(scope): message
#   types: feat fix chore docs refactor test perf build ci style revert
#   scope: lowercase kebab-case, mandatory
#   no body, no Co-authored-by, no trailers of any kind.
# Exempt: Git's own auto-generated "Merge ..." commits.
# usage: commit-message.sh <message-file>   (exit 0 = ok, 1 = reject)

file="$1"
[ -f "$file" ] || { echo "commit-message: no message file found." >&2; exit 1; }

# strip Git's comment lines and blank lines
body=$(grep -v '^#' "$file" | grep -v '^[[:space:]]*$')

if [ -z "$body" ]; then
  echo "commit-message: EMPTY commit message rejected." >&2
  exit 1
fi

subject=$(printf '%s\n' "$body" | head -n 1)

case "$subject" in
  "Merge "*) exit 0 ;;
esac

lines=$(printf '%s\n' "$body" | wc -l | tr -d ' ')
if [ "$lines" -gt 1 ]; then
  echo "commit-message: REJECTED - message must be ONE line, found $lines." >&2
  echo "  No body, no Co-authored-by, no trailers. Ever." >&2
  exit 1
fi

if printf '%s' "$subject" | grep -Eq '^(feat|fix|chore|docs|refactor|test|perf|build|ci|style|revert)\([a-z0-9][a-z0-9._-]*\): [^ ]'; then
  exit 0
fi

echo "commit-message: REJECTED - bad format." >&2
printf '  your line:  %s\n\n' "$subject" >&2
cat >&2 <<'EOF'
  required:  type(scope): message        <- one line, no exceptions

  types:  feat fix chore docs refactor test perf build ci style revert
  scope:  mandatory, lowercase kebab-case, e.g. (map) (atlas) (db-postgres)
  ok:     feat(map): add search filtering
  bad:    feat: add search        (no scope)
  bad:    fix bug                 (no type, no scope, no colon)
  bad:    Feat(Map): Add Search   (capital letters)
  bad:    anything + a Co-authored-by line
EOF
exit 1
