---
name: jj-vcs
description: Use when a repository contains a `.jj` directory, when the user mentions jj, Jujutsu, a change ID, a bookmark or a revset, or when git shows a detached HEAD in a repository that jj manages. Covers commit, split, squash, rebase, push, conflicts and undo with the jj CLI.
---

# Jujutsu (jj) for agents

## Overview

Jujutsu (`jj`) is a VCS that uses a Git repository as its storage backend.
The working copy is a commit (`@`). jj snapshots the files automatically at
the start of each `jj` command. There is no staging area and no `git add`.

Core rule: **in a repository with `.jj/`, use `jj` commands for all changes to
history.** Use `git` only for read-only commands. A colocated repository shows
a detached HEAD in `git status`. This is normal. Do not "fix" it.

This reference is for jj 0.47. Run `jj <command> --help` if a flag fails.

## Non-interactive use

The shell of the agent has no TTY. An editor or a diff editor blocks the command.

| Command | Blocks without | Non-interactive form |
|---|---|---|
| `jj describe` | `-m` | `jj describe -m "msg"` |
| `jj commit` | `-m` | `jj commit -m "msg" [paths]` |
| `jj split` | paths | `jj split -m "msg" path1 path2` |
| `jj squash` (two messages) | `-m` or `-u` | `jj squash -u` or `-m "msg"` |
| `jj new A B` (merge) | — | `jj new A B -m "merge"` |
| `jj resolve`, `jj diffedit`, `jj arrange`, `-i` | always | Edit the files directly (see Conflicts) |

Add `--no-pager` if the output stops at a pager. Use `jj diff --git` to get a
diff that you can read. The user config can set an external diff tool.

## Concepts

- **Change ID** (`kxqpmzlo`, letters k–z): stays the same when the commit is
  rewritten. Use it to refer to revisions.
- **Commit ID** (hex): changes at each rewrite.
- `@` is the working-copy commit. `@-` is its parent. `trunk()` is the main
  remote bookmark.
- **Bookmark** = a Git branch. A bookmark does **not** move when you make a
  new commit. Move it with `jj bookmark set` or `jj bookmark advance`.
  A bookmark follows its commit when jj rewrites it (squash, describe, rebase).
- `jj commit -m "msg" path1` commits `path1` only. The other changes stay in the new `@`.
- `jj restore path` also deletes a new file that no commit contains.
- jj rebases the descendants automatically after each rewrite.
- A conflict does not stop a command. jj stores the conflict in the commit.
- Commits in `immutable_heads()` (trunk, tags, untracked remote bookmarks)
  are read-only. Do not add `--ignore-immutable` without the approval of the user.

## Quick reference

| Task | Command |
|---|---|
| Status / log | `jj st`, `jj log`, `jj log -r 'all()' -n 20` |
| Show a revision | `jj show --git REV` |
| Diff of `@` / of a revision | `jj diff --git`, `jj diff --git -r REV` |
| Diff between two revisions | `jj diff --git --from A --to B` |
| Set the message of `@` and start a new change | `jj commit -m "msg"` |
| Commit some files only | `jj commit -m "msg" path1 path2` |
| Set the message of any revision | `jj describe -r REV -m "msg"` |
| Start a new change on top of REV | `jj new REV` |
| Insert a change before/after REV | `jj new -B REV` / `jj new -A REV` |
| Amend the parent with `@` | `jj squash` (add `-u` to keep the message of the parent) |
| Amend REV with some files of `@` | `jj squash --into REV path1` |
| Move changes between any revisions | `jj squash --from A --into B [paths]` |
| Distribute fixes to the right commits | `jj absorb` |
| Split a revision by files | `jj split -r REV -m "first part" path1` |
| Discard changes of files in `@` | `jj restore path1` |
| Delete a revision | `jj abandon REV` |
| Rebase a revision and its descendants | `jj rebase -s REV -o DEST` |
| Rebase the whole branch | `jj rebase -b @ -o trunk()` |
| Edit a revision in place | `jj edit REV` (prefer `jj new REV` + `jj squash`) |
| Revert a revision | `jj revert -r REV -o @` |
| Print a file at a revision | `jj file show -r REV path` |
| Blame | `jj file annotate path` |
| Stop tracking a file | `jj file untrack path` (add it to `.gitignore` first) |
| History of a change | `jj evolog -r REV` |
| Undo the last operation | `jj undo` |
| Restore an earlier state | `jj op log`, then `jj op restore OP_ID` |

## Bookmarks and remotes

| Task | Command |
|---|---|
| Fetch | `jj git fetch` |
| Create or move a bookmark | `jj bookmark set NAME -r REV` |
| Move a bookmark forward to `@-` | `jj bookmark move NAME --to @-` |
| List bookmarks | `jj bookmark list -a` |
| Track a remote bookmark | `jj bookmark track NAME@origin` |
| Push one bookmark (new or existing) | `jj git push -b NAME` |
| Push with a generated bookmark name | `jj git push -c @-` |
| Check a push first | `jj git push -b NAME --dry-run` |
| Delete a remote bookmark | `jj bookmark delete NAME`, then `jj git push --deleted` |

- `--allow-new` does not exist in jj 0.47. `jj git push -b` pushes a new bookmark.
- `jj branch` does not exist. Use `jj bookmark`.
- `jj git push` refuses commits without a description, with conflicts, or
  that are private. Fix the commit. Do not add `--allow-*` flags without approval.
- jj does a force-with-lease push of rewritten commits automatically.
- Push only when the user asks for it.

## Push and commit signing

The config can sign commits at push time (`git.sign-on-push = true`, or
`revsets.git-sign-on-push`). The signing key can require Touch ID or a
hardware agent that the agent cannot reach.

If `jj git push` fails with `Signing error` or `No private key found`:

1. Stop. Do not investigate the SSH agent.
2. Do not disable signing with `--config`.
3. Do the other local steps of the task. Push only once at the end.
4. Tell the user to run the push: `! jj git push -b NAME`.

Local commits show `(no signature)` until the push. This is normal.

## Conflicts

1. Find the conflicts: `jj st` or `jj log -r 'conflicts()'`.
2. Run `jj new CONFLICTED_REV` to make a resolution commit on top.
3. Edit the conflict markers in the files directly.
4. Run `jj st` to check that the conflict is gone.
5. Run `jj squash` to move the resolution into the conflicted commit.

The markers have the form `<<<<<<<`, `%%%%%%%` (a diff to apply), `+++++++`
(a full side) and `>>>>>>>`. Apply the `%%%%%%%` diff to the `+++++++` side.

## Revsets

| Revset | Meaning |
|---|---|
| `@`, `@-`, `@--` | Working copy, parent, grandparent |
| `REV::` / `::REV` | Descendants / ancestors (inclusive) |
| `A..B` | Ancestors of B that are not ancestors of A |
| `trunk()..@` | The current branch |
| `mine()`, `empty()`, `conflicts()` | Filters |
| `description(substring:"fix")` | Search messages |
| `bookmarks()`, `remote_bookmarks()` | Bookmarked commits |
| `A \| B`, `A & B`, `~A` | Union, intersection, negation |

Quote revsets in the shell: `jj log -r 'trunk()..@'`.

## Machine-readable output

```bash
jj log --no-graph -r 'trunk()..@' -T 'change_id.short() ++ " " ++ description.first_line() ++ "\n"'
jj diff --name-only -r REV
jj log --no-graph -r @ -T 'commit_id'
```

## Git command equivalents

| Git | jj |
|---|---|
| `git add` + `git commit -m` | `jj commit -m "msg"` |
| `git commit --amend` | `jj squash` (or `jj describe -m` for the message only) |
| `git checkout -b X` | `jj new trunk()`, later `jj bookmark set X -r @-` |
| `git switch X` | `jj new X` |
| `git stash` | `jj new @-` (the old `@` stays as a sibling) |
| `git rebase -i` | `jj rebase`, `jj squash`, `jj split`, `jj abandon` |
| `git reset --hard` | `jj restore` or `jj abandon @` |
| `git cherry-pick X` | `jj duplicate X -o @` |
| `git reflog` | `jj op log` |

## Common mistakes

- **`jj describe` or `jj commit` without `-m`.** The editor opens and the command blocks.
- **The bookmark stays on an old commit after `jj commit`.** Move it with `jj bookmark set`.
- **`jj commit` creates an empty `@` on top.** This is normal. Do not abandon it.
- **A file to ignore is committed.** jj tracks new files automatically.
  Add the file to `.gitignore`, then run `jj file untrack path`.
- **Use of `git commit`, `git rebase` or `git reset` in a jj repository.** jj
  imports the result, but the change IDs and the op log become confusing.
- **Removed commands.** `jj checkout` → `jj new`; `jj move` → `jj squash --from --into`;
  `jj obslog` → `jj evolog`; `jj branch` → `jj bookmark`.
- **A wrong operation.** Run `jj undo`. jj records every operation in `jj op log`.
