---
name: wrap-up
description: Summarize the current session into a Markdown note (one file per ticket or topic) in the user's session-notes folder, or change that folder. Run only when the user types /wrap-up.
argument-hint: "[note name] | -folder [new path]"
disable-model-invocation: true
---

# /wrap-up

Save what was done in this session as a short note so that a later session (or another person) can pick up the work by reading one page, without the full conversation.

Arguments: `$ARGUMENTS`

- empty: save the session, ask which name to use (step 2).
- `-folder` (also `--folder` or `folder`): show the current notes folder and stop.
- `-folder <path>` (also `--folder <path>` or `folder <path>`): move the notes folder (see "Changing the folder") and stop. Paths may contain spaces and may be quoted.
- anything else: save the session under that name (e.g. `/wrap-up ABC-123`, `/wrap-up login-timeout`).

## 1. Find the notes folder

The folder is the line `folder=<path>` of `~/.claude/wrap-up.conf`, shared by all projects. The plugin's setup hook creates that file (default folder `~/.claude/session-notes`) and copies the path into a block between `<!-- wrap-up:start -->` and `<!-- wrap-up:end -->` in a memory file at every session start: `~/.claude/CLAUDE.md` when the plugin is installed for the user, or the project's `CLAUDE.local.md` when it is installed for the project.

After a manual install (no hook), the config file or the block may be missing:

- no `~/.claude/wrap-up.conf`: create it with the default folder (absolute home path, in the platform's native format) and create the folder;
- no block in `~/.claude/CLAUDE.md` nor in the project's `CLAUDE.local.md`: add it at the end of `~/.claude/CLAUDE.md` (create the file if missing). Tell the user it was added and how to change the folder.

The block template is the file `claude-md-block.md` in this skill's base directory: copy it exactly, with every `<folder>` replaced by the absolute path of the notes folder.

## 2. Choose the note name

If a name was passed as an argument, use it. Otherwise:

1. Look for a ticket ID (pattern like `ABC-123`): first in the current git branch (`git branch --show-current`), then in the conversation (ticket mentioned by the user, commit messages).
2. Write a short title for the session (3-6 words, from what was actually worked on).
3. Ask the user once (use the AskUserQuestion tool if available) with these options:
   - the ticket ID, if one was found (recommended);
   - the session title;
   - type another name (free text).

File name: a ticket ID is kept as is (`ABC-123.md`); any other name is converted to lowercase kebab-case without accents or special characters (`login-timeout.md`).

## 3. Write or update the note

Read the existing file first if `<folder>/<name>.md` already exists. If its content is clearly about another subject, ask before mixing them.

Write in the language the user used in the session. When updating an existing note, keep the language the note already has.

One note per ticket, even when the work spans several projects (e.g. a frontend and a backend repository): each project gets its own section, so the note always says which project each item belongs to, and a single file holds the whole ticket.

The project name is the name of the git repository folder (`basename` of `git rev-parse --show-toplevel`); outside a git repository, use the current folder name. If the session changed files in more than one repository, write one section for each.

Gather facts, don't guess: current branch, commits made in this session (`git log --oneline` since the session started), PR link if any (`gh pr view --json url` when `gh` is available; skip silently otherwise).

Template for a new note:

```markdown
# <ticket or name> — <short title>

## Overview
The problem, and the root cause when known, in a few lines. Then the overall status across all projects and the next concrete step. Cross-project items (contracts between frontend and backend, deploy order) go here.

| Project | Branch | PR | Status |
|---|---|---|---|
| <project> | <branch> | <link or -> | <in progress / in review / done> |

---

## Project: <project>

### Current status
What is done in this project, what is missing, and the next concrete step.

### Decisions
- <decision> — <why>. Rejected alternatives worth remembering.

### Key files
- `path/to/file.ext:123` — what is there and why it matters (paths relative to this project).

### Pitfalls and learnings
Things that took time and that the code doesn't show (environment issues, misleading errors, test data needed).

### Sessions
#### <YYYY-MM-DD>
- What was done, tested, and left pending in this project in this session.
```

When the note already exists:

- rewrite the Overview and its table so they describe the state now (add a row for a new project, keep the rows of the other projects);
- if the note has no `## Project: <project>` section for the current project, add one at the end, after a `---` line;
- in the current project's section, rewrite "Current status", merge new items into Decisions, Key files and Pitfalls, remove items that are no longer true, and append a new `#### <YYYY-MM-DD>` entry under "Sessions" (never edit old entries);
- leave the sections of other projects unchanged unless this session changed them.

Rules:

- Keep the note short (about one page per project plus the session log). Write summaries, not transcripts, and no large code blocks: point to files and lines instead.
- Never write secrets (passwords, tokens, API keys, connection strings), personal data of customers, or local-only debug overrides. Notes may be shared with other people.
- Only write what happened in the session or what you verified. Mark open questions as open.

## 4. Finish

Reply with the file path, whether it was created or updated, the Overview status and the current project's "Current status". If the session produced something that looks like a reusable project rule (not ticket-specific), suggest adding it to the project's CLAUDE.md instead of keeping it only in the note.

## Changing the folder

For `/wrap-up -folder <new path>`:

1. Resolve the current folder (step 1) and the new absolute path. If they are the same, say so and stop.
2. Create the new folder. Move every file from the old folder to the new one. If a file with the same name already exists in the new folder, don't overwrite it: list the conflicts and ask the user what to do.
3. Delete the old folder only if it is empty after the move.
4. Write the new path to `~/.claude/wrap-up.conf` (`folder=<path>`), and update the path in the block of `~/.claude/CLAUDE.md` and of the current project's `CLAUDE.local.md`, wherever the block exists. The setup hook updates the block of other projects at their next session start.
5. Report the new path and the number of files moved.
