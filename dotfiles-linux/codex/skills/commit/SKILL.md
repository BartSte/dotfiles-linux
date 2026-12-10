---
name: commit
description: Create one or more focused commits from all staged changes, or write and review Conventional Commit messages. Use when Codex creates commits, suggests or edits commit text, summarizes staged changes for commits, splits staged work into logical commits, or reviews commit-message quality.
---

# Commit messages

Use Conventional Commits (`type(scope): description`). The scope is optional.
Write a short, lowercase imperative subject without a trailing period.
Preserve proper nouns. If the reason needs context, explain it in the body.

# Create commits

1. Inspect `git status --short` and `git diff --cached`. Use the initial staged
   diff as the full commit set.
2. Commit all staged changes in focused commits. Keep implementation, tests,
   and supporting docs together. Preserve unstaged edits in partially staged
   files and leave untracked files out.
3. Check that the commits contain exactly the initial staged changes and that
   the index is empty.

# Push

Push only on explicit request. `$commit and push` authorizes a push to the
requested or configured destination after the commit checks.
