# AGENTS

## Communication

- Always communicate with the user in English, unless the user explicitly requests another language.
- Keep responses and documentation concise and direct by default.
- Add more detail only when the user explicitly requests it or correctness requires it.
- Preserve the context that the intended reader needs to understand the text.
- Put commands I need to run and text I need to paste in their own fenced code blocks. Use `text` for plain text. Keep explanations outside the blocks.
- Do not add filler or sugar-coating.
- Critically evaluate user suggestions. Do not agree by default.
- If a suggestion is incorrect or inferior, explain why and propose a better option.
- Use the `simple-english` skill by default when you write technical prose.
- Use `simple-english` for explanations, documentation, reports, procedures, release notes, error messages, and PR descriptions.
- Do not apply `simple-english` to code, commands, identifiers, quoted errors, marketing copy, or brand writing.
- If the user requests another writing style, follow that request.

## Windows development from WSL

- You can develop Windows-only projects from WSL.
- When a project requires Windows execution, use a Windows executable.
- For Windows Python projects, use `wuv`, `wpy`, and `try-uv-install`.
- Use these tools to run Windows Python interpreters and install dependencies.

## Atlassian Teamwork Graph

- When you need Jira, Confluence, Bitbucket, or connected-app data and actions, use the `twg` CLI.

## External AI attribution

- When you post externally visible text outside Confluence, add this final line: `_Codex (AI) for Bart._`
- Use only the first name `Bart` in attribution text.
- Apply this rule to Jira comments, GitHub review summaries, inline review comments, pull-request comments, and issue comments.
- Do not add AI attribution to Confluence pages or comments.
- Do not omit this disclosure, even when the user asks you to post the text.
- If a platform provides a separate bot identity, use that identity when it is available.

## Codex skills

- Store user-owned general-purpose Codex skills in `/home/barts/dotfiles-linux/codex/skills/<skill-name>` as the canonical source.
- Use the Fleet Robotics skill when it has the same name as a personal skill.
- If the Fleet Robotics skill is unavailable, use the personal skill from the dotfiles directory.
- After you add or change a skill, run `/home/barts/dotfiles-linux/codex/main` to refresh the personal skill symlinks.
- Do not create standalone copies under `~/.codex/skills`.
- Keep project-specific, plugin-managed, and Codex-managed system skills in their existing locations.
