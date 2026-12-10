#!/bin/sh
# git-policy CI helper - validates every commit in a git-log range with
# the same scripts the local hook runs (checks/*.sh).
# usage: check-commits.sh <range> [max-count]

range="${1:-HEAD}"
max="${2:-200}"
here=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
status=0

git log --no-merges --format=%H -n "$max" $range > "$0.list" 2>/dev/null || {
  echo "git log failed for range: $range" >&2
  exit 1
}

for sha in $(cat "$0.list"); do
  short=$(printf '%s' "$sha" | cut -c1-7)
  tmp=$(mktemp)
  git log -1 --format=%B "$sha" > "$tmp"
  if out=$(sh "$here/checks/commit-message.sh" "$tmp" 2>&1); then
    :
  else
    printf '=== commit %s ===\n' "$short"
    printf '%s\n' "$out"
    status=1
  fi
  rm -f "$tmp"
done
rm -f "$0.list"

if [ "$status" -eq 0 ]; then
  echo "commit-message: all checked commits follow the rule."
fi
exit $status
