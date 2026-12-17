#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
test_directory=$(mktemp -d)
trap 'rm -rf "$test_directory"' EXIT
export TEST_SESSION_DIRECTORY="$test_directory/sessions"
export TEST_TMUX_LOG="$test_directory/tmux-log"
mkdir -p "$test_directory/bin" "$TEST_SESSION_DIRECTORY"

cat > "$test_directory/bin/tmux" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$TEST_TMUX_LOG"
case "$1" in
    has-session)
        if [[ $3 == =* ]]; then
            [[ -f "$TEST_SESSION_DIRECTORY/${3#=}" ]]
        else
            for session_file in "$TEST_SESSION_DIRECTORY/$3"*; do
                [[ ! -f "$session_file" ]] || exit 0
            done
            exit 1
        fi
        ;;
    display-message)
        # display-message expects a pane target. A trailing colon selects
        # the active window in an exact session match.
        [[ $4 == =*: ]] || exit 1
        session_name=${4#=}
        if [[ $5 == '#{session_id}' ]]; then
            printf '$1\n'
        else
            cat "$TEST_SESSION_DIRECTORY/${session_name%:}"
        fi
        ;;
    new-session) printf '%s\n' "$6" > "$TEST_SESSION_DIRECTORY/$4" ;;
    list-windows) printf '%s\n' nvim shell codex ;;
esac
SH
chmod +x "$test_directory/bin/tmux"
export PATH="$test_directory/bin:$PATH"
export TMUX=test-client

# Two projects can open the same PR or branch without sharing a session.
for project_name in 'project one' 'project.two'; do
    project="$test_directory/projects/$project_name"
    mkdir -p "$project"
    git -C "$project" init -q -b main
    git -C "$project" -c user.name=Test -c user.email=test@example.com commit --allow-empty -qm base
    for branch in pr-123 feature-login; do
        worktree="$test_directory/worktrees/$project_name/$branch"
        git -C "$project" worktree add -q -b "$branch" "$worktree"
        session_name="${project_name//./_}--$branch"
        [[ $("$repo_root/bin/tsp" --prepare-only "$worktree") == '$1' ]]
        [[ $(cat "$TEST_SESSION_DIRECTORY/$session_name") == "$worktree" ]]
        [[ $(tail -n 1 "$TEST_TMUX_LOG") == "display-message -p -t =$session_name: #{session_id}" ]]

        "$repo_root/bin/tsp" "$worktree"
        [[ $(cat "$TEST_SESSION_DIRECTORY/$session_name") == "$worktree" ]]
        [[ $(tail -n 1 "$TEST_TMUX_LOG") == "switch-client -t =$session_name" ]]

        # An existing session retains its path and does not run creation hooks again.
        "$repo_root/bin/tsp" "$worktree" --hook 'exit 99'
        [[ $(tail -n 1 "$TEST_TMUX_LOG") == "switch-client -t =$session_name" ]]

        # Outside tmux, attach to the existing session.
        TMUX= "$repo_root/bin/tsp" "$worktree"
        [[ $(tail -n 1 "$TEST_TMUX_LOG") == "attach-session -t =$session_name" ]]

        printf '%s\n' "$project" > "$TEST_SESSION_DIRECTORY/$session_name"
        if "$repo_root/bin/tsp" "$worktree" > /dev/null 2>&1; then
            printf 'FAIL: conflicting session path was accepted\n' >&2
            exit 1
        fi
    done

    # A linked worktree with the same session-name prefix is already open.
    printf '%s\n' "$worktree" > "$TEST_SESSION_DIRECTORY/$session_name"
    main_session_name="${project_name//./_}"
    "$repo_root/bin/tsp" "$project"
    [[ $(cat "$TEST_SESSION_DIRECTORY/$main_session_name") == "$project" ]]
    [[ $(tail -n 1 "$TEST_TMUX_LOG") == "switch-client -t =$main_session_name" ]]
    [[ $(cat "$TEST_SESSION_DIRECTORY/$session_name") == "$worktree" ]]

    "$repo_root/bin/tsp" "$project" --hook 'exit 99'
    [[ $(tail -n 1 "$TEST_TMUX_LOG") == "switch-client -t =$main_session_name" ]]
done

if "$repo_root/bin/tsp" --prepare-only > /dev/null 2>&1 ||
    "$repo_root/bin/tsp" --prepare-only "$test_directory/missing" > /dev/null 2>&1; then
    printf 'FAIL: prepare-only accepted a missing directory\n' >&2
    exit 1
fi

printf 'PASS: separate main and worktree sessions, reuse, attach, and conflicting paths\n'
