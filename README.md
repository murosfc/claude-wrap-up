# claude-wrap-up

A [Claude Code](https://claude.com/claude-code) plugin that saves a short summary of each session to a Markdown file, **one file per ticket**, and loads it back when you return to that ticket.

- `/wrap-up` at the end of a session: Claude writes or updates `ABC-123.md` with the current status, decisions, key files, pitfalls and a dated log of the session, separated by project.
- `/un-wrap ABC-123` at the start of a later session: Claude reads that one page instead of you explaining everything again or Claude searching commits and code. It saves time and tokens.

## Installation

### As a plugin (recommended)

In Claude Code:

```
/plugin marketplace add murosfc/claude-wrap-up
/plugin install wrap-up@claude-wrap-up
```

Claude Code asks where to install the plugin. From the command line, pass `--scope`: `claude plugin install wrap-up@claude-wrap-up --scope project`.

| Scope | Available in | Where the plugin writes its CLAUDE.md block |
|---|---|---|
| **User** | all your projects | `~/.claude/CLAUDE.md` |
| **Project** | this repository, for everyone who uses it (the setting is committed in `.claude/settings.json`) | `CLAUDE.local.md` of the project |
| **Local** | this repository, only for you | `CLAUDE.local.md` of the project |

Restart Claude Code after installing. At the start of the first session, the plugin creates the default notes folder and adds its block to the file above (see [How Claude knows about the notes](#how-claude-knows-about-the-notes)). The project's `CLAUDE.local.md` is personal: the plugin adds it to the repository's `.git/info/exclude`, so it is never committed and the `.gitignore` is not changed.

In every scope the notes go to the **same folder**, so a ticket that spans several repositories still has a single note. To update the plugin later: `/plugin marketplace update claude-wrap-up`.

### Manually

Copy the two skill folders to your personal skills folder:

```bash
git clone https://github.com/murosfc/claude-wrap-up.git
mkdir -p ~/.claude/skills
cp -r claude-wrap-up/skills/wrap-up claude-wrap-up/skills/un-wrap ~/.claude/skills/
```

Without the plugin's setup hook, the notes folder and the block in `~/.claude/CLAUDE.md` are created on the first `/wrap-up`.

## Usage

### Save a session: `/wrap-up`

| Command | What it does |
|---|---|
| `/wrap-up` | Summarizes the session and asks which name to use for the note (see below). |
| `/wrap-up <name>` | Summarizes the session under that name, e.g. `/wrap-up ABC-123` or `/wrap-up login-timeout`. |
| `/wrap-up -folder` | Shows the current notes folder. |
| `/wrap-up -folder <path>` | Changes the notes folder and **moves all existing notes** to it. `--folder` and `folder` also work. |

**Naming.** When no name is given, Claude asks you to pick one of:

1. the **ticket ID** found in the git branch name or in the conversation (e.g. branch `ABC-123-fix-login` gives `ABC-123.md`), recommended;
2. a **title** Claude writes from what was done in the session;
3. a **name you type**.

Ticket IDs are kept as they are (`ABC-123.md`); other names become lowercase kebab-case (`login-timeout.md`).

**Updating.** Running `/wrap-up` again for the same ticket updates the same file: the status, decisions and key files are rewritten to match the current state, and a new dated entry is added to the session log. Old log entries are never edited.

### Resume a ticket: `/un-wrap`

| Command | What it does |
|---|---|
| `/un-wrap <name>` | Loads `<name>.md`, e.g. `/un-wrap ABC-123`. Accepts partial names and searches the notes when there's no exact match. |
| `/un-wrap` | Uses the ticket ID in the current branch name, or lists the latest notes for you to choose from. |
| `/un-wrap <topic>` | Searches titles, then contents, e.g. `/un-wrap login timeout`. Loads the note when only one matches, otherwise asks which one. |
| `/un-wrap -list` | Lists all saved notes: ticket, title, projects and date of the last session, newest first. `--list` and `list` also work. |

Claude summarizes the note (status, next step, pitfalls), points out anything that no longer matches the repository (missing branch or files), and then waits for your instructions.

You can also just ask, in any session: *"which contexts do we have?"*, *"is there a note about the login timeout?"*. The CLAUDE.md block tells Claude to answer from the notes folder.

There is no index file to keep in sync: the list is built each time from the first line (`# ABC-123 — title`), the project sections and the session dates of each note, so it never gets out of date, even when files are moved, deleted or synced from another computer.

> If another plugin or skill uses the same name, call them with the plugin prefix: `/wrap-up:wrap-up` and `/wrap-up:un-wrap`.

## Notes folder

The default folder is `~/.claude/session-notes/`. Its path is stored in `~/.claude/wrap-up.conf` (`folder=<path>`), shared by all projects and scopes.

To keep the notes in a synced or shared place (OneDrive, Google Drive, Dropbox, a shared network folder, a git repository), change it:

```
/wrap-up -folder C:\Users\me\OneDrive\Claude\session-notes
/wrap-up -folder "C:\Users\me\Google Drive\claude-notes"
/wrap-up -folder ~/Dropbox/claude-notes
```

All files are moved from the old folder to the new one, and the CLAUDE.md block is updated (in other projects installed with project scope, at their next session start). Files that already exist in the new folder are never overwritten: Claude lists the conflicts and asks what to do.

> **Backups are your responsibility.** The notes are ordinary files on your computer and the plugin doesn't back them up. The default folder is lost if the disk fails or the computer is formatted or replaced. Point the notes folder at a cloud-synced folder (OneDrive, Google Drive, Dropbox) or include it in your own backups.

## How Claude knows about the notes

At the start of each session, the plugin makes sure this block is in `~/.claude/CLAUDE.md` (user scope) or in the project's `CLAUDE.local.md` (project and local scope). Claude Code loads both files in every session:

```markdown
<!-- wrap-up:start -->
## Session notes (wrap-up plugin)
Notes folder: /home/me/.claude/session-notes
...
<!-- wrap-up:end -->
```

It tells Claude where the notes are and to read `<ticket>.md` first when you ask about the history of a ticket ("what did we do on ABC-123?") or start working on a branch with a ticket ID. The block is written only when it is missing or out of date (new folder, new plugin version). Don't edit the text between the markers: the plugin rewrites it. To uninstall completely, uninstall the plugin, then delete the block and `~/.claude/wrap-up.conf`.

## Note format

There is **one note per ticket**, even when the ticket spans several projects (e.g. a frontend and a backend repository). Each project has its own section, named after its git repository folder, so you always know which project a decision or file belongs to, and a single search finds the whole ticket.

Each `/wrap-up` updates the Overview and only the section of the project it runs in. The first `/wrap-up` from another repository adds that project's section to the same file.

```markdown
# ABC-123 — Fix login timeout

## Overview
Problem, root cause, overall status and next step; cross-project items such as API contracts or deploy order.

| Project | Branch | PR | Status |
|---|---|---|---|
| web-frontend | ABC-123 | https://github.com/org/web-frontend/pull/42 | in review |
| api-backend | ABC-123 | https://github.com/org/api-backend/pull/17 | in progress |

---

## Project: web-frontend
### Current status
### Decisions
### Key files
### Pitfalls and learnings
### Sessions
#### 2026-12-11

---

## Project: api-backend
### Current status
...
```

`/un-wrap ABC-123` focuses on the section of the repository you are in and shows one status line for each of the other projects.

Notes are written in the language you use in the session (an existing note keeps its language) and are kept to about one page per project plus the log.

## Privacy

Notes are plain text files and may be shared with other people. The plugin tells Claude never to write passwords, tokens, API keys, connection strings, customer personal data or local debug settings into them. Still, review a note before sharing its folder.

## License

[MIT](LICENSE)
