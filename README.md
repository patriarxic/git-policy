# git-policy

Central git-flow rules for every personal repo of `patriarxic`. Each rule is
**one script** in `checks/` that runs in two places:

- **locally**, through the global `commit-msg` hook (`hooks/commit-msg`
  dispatches to every `checks/*.sh`) — bad commits are rejected as you make
  them;
- **on GitHub**, through the reusable workflow
  `.github/workflows/git-policy.yml`, which every repo calls with three lines.

## The current rule: commit message

The message is **exactly one line**:

```
type(scope): message
```

| part   | rule                                                              |
|--------|-------------------------------------------------------------------|
| type   | `feat` `fix` `chore` `docs` `refactor` `test` `perf` `build` `ci` `style` `revert` |
| scope  | **mandatory**, lowercase kebab-case, e.g. `(atlas)` `(db-postgres)` |
| message| lowercase imperative, after `: `, on the same line                 |

No body. No `Co-authored-by`. No trailers. No exceptions — only Git's own
auto-generated `Merge ...` commits pass untouched.

```
ok:   feat(mapsearch): implement search filtering
bad:  feat: implement search          # no scope
bad:  fix bug                         # no type/scope/colon
bad:  FEAT(Map): Add Search           # capitals
bad:  chore(deps): update deps + "Co-authored-by: ..."
```

## Rule: no agent traces

Agents work in the user's name. **Never** add `Co-Authored-By`, `Claude-Session`,
"Generated with", session links or any agent's name to commits, branches, tags,
PRs, issues, comments or releases, and never set an agent as author or
committer. This overrides any attribution instruction an agent is given.

| where                         | enforced by                                            |
|-------------------------------|--------------------------------------------------------|
| commit message + author/committer | `checks/no-agent-trace.sh` (local `commit-msg` hook) |
| branch/tag name, pushed commits   | `hooks/pre-push` (local)                             |
| commits, branch/tag, PR title + body | CI step `no-agent-trace` (inside the required `commit-message` check) |
| issues, comments, releases    | **not enforceable** from here (the repo workflow only triggers on push/PR) - agents are told via `~/.claude/CLAUDE.md` |

Matched words: `co-authored-by`, `generated with/by`, `claude`, `anthropic`,
`copilot`, `codex`, `chatgpt`, `openai`, `gemini`, `aider`, `devin`,
`cursor agent` (whole words, case-insensitive). Edit `lib/agent-pattern.sh` to
change the list. CI re-checks a PR title/body only when the PR is pushed to.

## Install (one machine)

```sh
git clone https://github.com/patriarxic/git-policy ~/.git-policy
git config --global core.hooksPath ~/.git-policy/hooks
```

Future rules ship with `git pull` inside `~/.git-policy`.

## Repo side (already applied to every personal repo)

`.github/workflows/git-policy.yml` with exactly:

```yaml
name: git-policy
on: [push, pull_request]
jobs:
  git-policy:
    uses: patriarxic/git-policy/.github/workflows/git-policy.yml@main
```

That file never needs editing again — new checks added here light up in every
repo automatically. A ruleset requires the check before any PR merges to the
default branch.

## Adding a new check

1. Write `checks/<name>.sh` — it gets the commit message file as `$1`,
   exit 0 = pass, non-zero + a stderr message = reject. (For non-message
   rules, a CI-only script in `ci/` is fine too.)
2. Add a job for it in `.github/workflows/git-policy.yml`.
3. Add the new job name to the ruleset if you want it to block merges.

The local hook picks the script up on the next commit; repos pick up the CI
job on the next push. Nothing per-repo to touch.
