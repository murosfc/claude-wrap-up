<!-- wrap-up:start -->
## Session notes (wrap-up plugin)
Notes folder: <folder>

- `/wrap-up` saves a summary of the session in this folder, one Markdown file per ticket or topic, named after the ticket ID (e.g. `ABC-123.md`). `/un-wrap <name>` loads one back.
- When the user asks about past work, history or context of a ticket or topic, or starts working on a branch whose name contains a ticket ID, read `<folder>/<ticket>.md` first (list or search the folder when the name isn't exact), before searching git history or code.
- When the user asks which notes or contexts exist, or whether there is one about a topic, list or search the folder as `/un-wrap -list` does: read only the first line (`# <ticket> — <title>`), the `## Project:` lines and the `####` session dates of each note, and search the contents only when the titles don't match.
- The notes summarize past sessions: verify file paths and code against the current repository before relying on them.
<!-- wrap-up:end -->
