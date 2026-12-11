---
name: un-wrap
description: Load a session note saved by /wrap-up (one Markdown file per ticket or topic) to resume work on it. Run only when the user types /un-wrap.
argument-hint: "[ticket or note name]"
disable-model-invocation: true
---

# /un-wrap

Load the note of a ticket or topic saved by `/wrap-up`, so this session starts with its context.

Arguments: `$ARGUMENTS`

## 1. Find the notes folder

Read the path from the line `Notes folder: <path>` inside the `<!-- wrap-up:start -->` ... `<!-- wrap-up:end -->` block of `~/.claude/CLAUDE.md`. If there is no block, use `~/.claude/session-notes/`. If that folder doesn't exist or is empty, tell the user that no notes were saved yet (`/wrap-up` creates them) and stop.

## 2. Find the note

- With an argument: look for `<folder>/<argument>.md`. A ticket ID is used as is; any other name is also tried in lowercase kebab-case. If there's no exact match, search file names (and then file contents) for the argument.
- Without an argument: look for a ticket ID in the current git branch name (`git branch --show-current`) and use it.
- If nothing or more than one file matches, list the candidates (or the 10 most recently modified notes) and ask the user which one to load.

## 3. Load it

Read the whole note. A note has an Overview and one `## Project: <name>` section per project (named after the git repository folder). The current project is the one whose name matches the current repository (`basename` of `git rev-parse --show-toplevel`). Then:

1. Check the current project's section against the current state: does its branch exist, and is it the checked-out one? Do its key files still exist? Mention anything that no longer matches; don't change the note.
2. Reply with a short summary: the title, the Overview status, the current project's "Current status", next step and relevant pitfalls, and one line per other project with its status. If no section matches the current repository, summarize every project.
3. Don't start working on the next step by yourself: ask the user what to do.

Treat the note as a summary written by a past session, not as verified truth: check code and paths before relying on them.
