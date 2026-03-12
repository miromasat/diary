---
name: diary
description: 'Review git status and git diff, summarize what has changed since the last commit, and append a standardized diary entry to diaries/DD-MM-YYYY.md.'
license: MIT
---

# Diary

Use this skill when the user wants a diary entry, work log, changelog note, or daily record based on the current uncommitted Git changes.

## Required workflow

1. Confirm the workspace is inside a Git repository by running `git rev-parse --show-toplevel`.
2. Run `git status --short` to capture modified, staged, deleted, renamed, and untracked files.
3. Run `git diff --stat HEAD` for a compact overview of tracked changes since the last commit.
4. Run `git diff HEAD` to understand the actual code or content changes since the last commit.
5. If `git status --short` is empty, tell the user there is nothing new to record and do not append an entry.
6. If the diff is large or ambiguous, inspect the changed files listed by `git status --short` so the summary stays accurate.
7. Build exactly four single-line fields:
   - `TIMESTAMP`: the current local timestamp in `YYYY-MM-DDTHH:MM:SS±ZZZZ` format.
   - `WHAT`: a short 3-8 word headline describing the main work.
   - `ONE_PARAGRAPH_SUMMARY`: one plain-text paragraph summarizing the net effect of the changes since the last commit. Mention important files or components when helpful.
   - `TIME_THIS_WOULD_LIKELY_TAKE`: a realistic estimate such as `15m`, `45m`, `2h`, or `1d`.
8. Include untracked files from `git status --short` in the summary when relevant because `git diff HEAD` may not include them.
9. Before appending, sanitize each field so it stays on one line:
   - replace pipe characters with hyphens
   - replace newlines with spaces
   - collapse repeated spaces
   - trim leading and trailing whitespace
10. Append the entry from the repository root with the following logic:

```bash
mkdir -p diaries
diary_file="diaries/$(date +%d-%m-%Y).md"

if [ ! -f "$diary_file" ]; then
  printf '|TIMESTAMP|WHAT|ONE_PARAGRAPH_SUMMARY|TIME_THIS_WOULD_LIKELY_TAKE|\n' > "$diary_file"
  printf '|---|---|---|---|\n' >> "$diary_file"
fi

printf '|%s|%s|%s|%s|\n' "$TIMESTAMP" "$WHAT" "$ONE_PARAGRAPH_SUMMARY" "$TIME_THIS_WOULD_LIKELY_TAKE" >> "$diary_file"
```

11. The bundled script `./scripts/append-diary-entry.sh` mirrors this append behavior and can be inspected or reused if you need a reference implementation.
12. After appending, report the file path that was updated and the exact row that was added.

## File format

The diary file lives at `diaries/DD-MM-YYYY.md` relative to the active repository root.

If the daily file does not exist yet, create it as a Markdown table with:

```markdown
|TIMESTAMP|WHAT|ONE_PARAGRAPH_SUMMARY|TIME_THIS_WOULD_LIKELY_TAKE|
|---|---|---|---|
```

Then append one new row in the same pipe-delimited format.

## Example row

```markdown
|2026-03-12T08:47:46-0700|Created diary plugin|Packaged the diary skill as a Copilot CLI plugin, added a manifest and documentation, and prepared the repository for installation through `copilot plugin install miromasat/diary`.|45m|
```

## Guardrails

- Only append one new record per request unless the user explicitly asks for multiple entries.
- Do not rewrite, reorder, or deduplicate older entries.
- Do not create a diary entry when there are no changes to summarize.
- Do not stage, commit, or discard files as part of this skill.
