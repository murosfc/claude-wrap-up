---
name: un-wrap
description: Load a session note saved by /wrap-up (one Markdown file per ticket or topic) to resume work on it, or list the saved notes. Run only when the user types /un-wrap.
argument-hint: "[ticket, note name or topic] | -list"
disable-model-invocation: true
---

# /un-wrap

Load the note of a ticket or topic saved by `/wrap-up`, so this session starts with its context.

Arguments: `$ARGUMENTS`

- empty: load the note of the ticket in the current branch name (step 2).
- `-list` (also `--list` or `list`): list the saved notes (see "Listing the notes") and stop.
- anything else: a ticket ID, a note name or a topic to search for (e.g. `/un-wrap ABC-123`, `/un-wrap login timeout`).

## 1. Find the notes folder

Read the path from the line `folder=<path>` of `~/.claude/wrap-up.conf`. If that file doesn't exist, use `~/.claude/session-notes/`. If that folder doesn't exist or is empty, tell the user that no notes were saved yet (`/wrap-up` creates them) and stop.

## 2. Find the note

- With an argument: look for `<folder>/<argument>.md`. A ticket ID is used as is; any other name is also tried in lowercase kebab-case. If there's no exact match, search for the argument (case-insensitive, any of its words) in file names, then in the titles (first line of each note), then in the contents.
- Without an argument: look for a ticket ID in the current git branch name (`git branch --show-current`) and use it.
- If more than one file matches, list the candidates as in "Listing the notes" and ask the user which one to load. If nothing matches, say so and show the 10 most recent notes.

## 3. Load it

Read the whole note. A note has an Overview and one `## Project: <name>` section per project (named after the git repository folder). The current project is the one whose name matches the current repository (`basename` of `git rev-parse --show-toplevel`). Then:

1. Check the current project's section against the current state: does its branch exist, and is it the checked-out one? Do its key files still exist? Mention anything that no longer matches; don't change the note.
2. Reply with a short summary: the title, the Overview status, the current project's "Current status", next step and relevant pitfalls, and one line per other project with its status. If no section matches the current repository, summarize every project.
3. Don't start working on the next step by yourself: ask the user what to do.

Treat the note as a summary written by a past session, not as verified truth: check code and paths before relying on them.

## Listing the notes

Build the list from the notes themselves (there is no index file), reading only what is needed: the first line of each `*.md` (`# <ticket or name> — <title>`), its `## Project: <name>` lines and its `#### <YYYY-MM-DD>` session headings (e.g. with `grep`), not the whole files.

Show a table sorted by last session, newest first:

| Note | Title | Projects | Last session |
|---|---|---|---|
| `ABC-123` | Fix login timeout | web-frontend, api-backend | 2026-12-11 |

The last session is the latest `#### <YYYY-MM-DD>` heading; use the file's modification date when there is none. With many notes, show the 30 most recent and say how many there are in total. End with a reminder that `/un-wrap <note>` loads one.
