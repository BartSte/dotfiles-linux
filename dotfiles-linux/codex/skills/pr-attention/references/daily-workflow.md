# Daily terminal workflow

Use Bart's existing Neovim, Octo, tmux, and worktree tools for the daily pass.
The queue records deferrals and reads saved review checkpoints.
Codex reviews PRs, resolves conflicts, and assesses feedback in separate interactive tmux windows.

## Open the queue

In Neovim, run `:PrAttention` or press `<leader>pp`.
The former combined picker remains available through `<leader>pi`. The other PR filters remain available.
The configuration lives under `/home/barts/dotfiles/nvim/lua/helpers/pr_attention.lua`.
Discovery reuses `helpers/pr_inbox.lua` and the account-aware `gh` wrapper from Bart's dotfiles.

The daily queue uses the default GitHub inbox order.
It shows direct review requests, team review requests, drafts, PRs waiting for review or checks, PRs that need action, PRs ready to merge, and PRs in the merge queue.
Secondary details appear below the selected PR as the cursor moves.
Selected details show the review decision and CI result first.
They also show the author, target branch, full activity time, and diff size.
Missing CI metadata appears as `CI not reported`.
The pencil icon marks a draft. The approval column shows `○ 0/2`, `◐ 1/2`, or `✓ 2/2`.
A `+` after the count means that the total is unknown. Select the PR to see the reason.
If GitHub reports approval without a count, the column shows `✓`.
Each group heading shows its current sort order.
Unresolved decisions and failures remain visible without selection.
Press `F` to show Review follow-ups below the inbox sections. The section starts hidden.
It shows previously reviewed PRs with a changed head or a comment from someone else since your last review or local checkpoint.
Active review requests take priority. Use `<leader>pi` to find previously reviewed PRs without recent changes.
Press `a` to show checked and deferred inbox entries.

For your open PRs, the selected row shows pending review requests and feedback on the current head.
`Request review` appears when GitHub requires a review and there is no pending request or follow-up candidate.
`Consider re-requesting @reviewer` appears when the PR head changed after that person's review.
Check that you addressed the feedback before you request another review.
Both reminders stay visible when the row is unselected.
Press `<CR>` or `<C-b>` to open the PR and send a request.
Press `<C-r>` to refresh the queue after you send it.

## Choose the appropriate route

| Key | Action |
| --- | --- |
| `<CR>` | Open the PR in Octo for inspection, comments, or a manual review. |
| `<localleader>po` | Open Neovim in the existing PR session, or open the selected PR worktree. |
| `R` | Review the PR with Codex and add findings to a pending review automatically. |
| `C` | Rebase your PR and resolve conflicts with Codex. Finish with committed changes, then approve or run the force push yourself. |
| `A` | Assess feedback on your PR and propose changes and replies with Codex. |
| `m` | Merge the selected PR. |
| `M` | Enable auto-merge for the selected PR. |
| `<C-b>` | Open the PR in the browser for media or other context. |
| `s` | Defer the displayed snapshot until tomorrow. |
| `u` | Remove the local checkpoint and deferral for the selected PR. |
| `a` | Show or hide checked and deferred entries. |
| `F` | Show or hide review follow-ups. |
| `S` | Sort the group under the cursor. |
| `<C-r>` | Refresh the queue from GitHub. |
| `<C-c>` | Close the queue or its preview. |
| `?` | Show the complete key list. |

The local leader is a comma, so press `,po` to open the worktree.

Press `S` on a group heading or PR row. Choose repository, activity date, or diff size.
The sort order applies to that group for the current Neovim session.

For a quick review, use Octo directly and return with `<leader>pp`.
For an approval-only decision, inspect the relevant context and use Octo's normal review submission flow.
The queue does not submit an approval automatically.

Both merge shortcuts ask for confirmation and use Octo's configured merge method.
If the PR head changed, refresh the queue and inspect the new commit before retrying.
If all requirements are met, `M` can merge the PR immediately.
If the branch uses a merge queue, GitHub uses the queue's merge method.

Press `R` to start an unattended Codex review in a separate tmux window.
The shortcut prepares the selected PR worktree and starts Codex there with the PR URL and expected head.
Pressing `R` authorizes Codex to add new findings to your pending review for that PR.
Codex uses the `pr-post` procedure with **Keep pending** and skips draft approval.
Codex preserves your existing comments and reports any that need attention.
Codex adds actionable findings inline on valid lines in the current PR diff.
If a finding has no valid diff anchor, Codex can add it to the pending review body if it can preserve existing text.
Codex verifies that the review remains pending and reports any findings it could not add.

Press `C` for conflicts in your own open PR.
Codex starts alongside Neovim in a dedicated PR session and rebases the PR onto the current base branch.
This action authorizes local conflict resolutions, tests, and commits.
Codex must preserve the intent of both changes and ask you about unclear product decisions.
On success, the rebase is complete and all intended changes are committed.
The worktree must be clean, with no staged changes or unfinished Git operation.
Codex shows the commits, resolution diff, test results, and exact push command for inspection.
Press `<localleader>po` to inspect the rebased commits in Neovim.
The command targets the PR source repository and branch, including forks.
It uses an explicit `--force-with-lease=refs/heads/<source-branch>:<recorded-remote-SHA>` lease.
Codex stops before pushing. Approve that push in the session or run the displayed command yourself.
If tests fail or a decision blocks progress, Codex must report the blocker instead of claiming success.

Press `A` to start `pr-respond` for your own open PR.
Codex runs alongside Neovim in a dedicated tmux session for the PR worktree.
Codex assesses reviewer feedback and proposes numbered changes and replies.
Codex asks for approval before it makes local changes and commits.
Codex asks for separate approval before it pushes commits or posts replies.
At final approval, press `<localleader>po` to open Neovim in the worktree.
Use the Diffview command from Codex to inspect the local commits.
Press `A` again to return to the Codex window.
The Neovim window remains available through `<localleader>po` after Codex exits.

These actions require Neovim inside tmux and the `codex` executable.
For `R`, Codex opens in the current tmux session. Focus stays on the queue for all three actions.
Codex window names show the PR and the task.
The initial prompt starts the task automatically. You can follow progress and reply in that window.
When a review starts, Neovim shows its PR number and tmux labels the window `[reviewing]`.
When the review turn ends, tmux shows a message and labels the window `[done]`. Open that window for the result.
A repeated shortcut returns to the window for that PR and task.
This also works after a Neovim restart and preserves the conversation and local worktree changes.
After Codex exits or its window closes, a shortcut prepares a new session through the usual worktree checks.
Use `Alt+<window number>` to return to the Neovim window or select another tmux window.
Codex continues while you use Neovim and does not depend on Neovim remaining open.
If there is no dedicated PR session, press `<localleader>po` to open the project through tmux.

The shortcut fetches the current PR head through the base repository, including PRs from forks.
If there is no dedicated PR session and the clean checkout is behind, `<localleader>po` fast-forwards it before opening the tmux session.
If the remote head differs from the selected snapshot, refresh the queue before opening the worktree.
If an update needs local changes removed or history rewritten, the shortcut stops and explains the blocker.
It also stops for unfinished Git operations and ignored files that the update would overwrite.
Inspect these blockers before updating the worktree. The shortcut preserves local commits and changes.
Return to the queue and refresh after completing work through Octo, Codex, or the browser.

## Interpret checkpoints

Checkpoints use this shared location:

`${XDG_STATE_HOME:-$HOME/.local/state}/codex/pr-attention/<host>/<login>/checkpoints/<sha256-of-PR-URL>.json`

The terminal queue owns these versioned records. They contain no write authorization.
Keep `queue.json`, proposal history, and checkpoint files separate.
Read a checkpoint only for the matching authenticated host, login, and canonical PR URL.
Use `baseline_head` and `baseline_at` as the last explicit local assessment.
A record without those fields represents deferral only, not completed assessment.
Prefer a newer submitted review when its timestamp follows that assessment.
Never represent a local checkpoint as `/review` output or GitHub approval.

The fingerprint covers the head, PR activity, recent reviews, the latest review request, merge state, checks, and inclusion sources.
New evidence resurfaces a checked or deferred PR. A due deferral becomes eligible again.
Activity is a discovery signal. Inspect the conversation before claiming that a reply needs action.
Deferral alone does not advance the assessment baseline.

## Coverage and limits

The queue collects metadata first and reports searches that exceed GitHub's 1,000-result limit.
It inspects the latest 20 reviews per PR. It labels missing review baselines when earlier history exists.
For follow-ups, it checks the latest 10 PR conversation comments and recent comment-only reviews.
For authored PRs, the queue reads up to 30 entries from each reviewer status list.
If the lists are incomplete, the selected row shows that limit and displays known pending requests.
Request history and recent metadata do not replace a complete conversation assessment for selected work.
The queue currently uses all accessible repositories for the selected account and host.

After a force push or divergent history, inspect both snapshots in the worktree and the complete PR in Octo.
A comparison alone cannot establish that an earlier concern is resolved.
The worktree shortcut currently supports github.com. Other hosts retain Octo and browser inspection.
