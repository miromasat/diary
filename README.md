# diary

`diary` is a GitHub Copilot CLI plugin that packages a single skill for turning the current repository's uncommitted Git work into a daily log entry.

The skill reviews `git status` and `git diff`, writes a concise summary of what changed since `HEAD`, and appends a row to `diaries/DD-MM-YYYY.md` in this format:

```text
|TIMESTAMP|WHAT|ONE_PARAGRAPH_SUMMARY|TIME_THIS_WOULD_LIKELY_TAKE|
```

## Install

```bash
copilot plugin install miromasat/diary
```

## Use

Ask Copilot to use the `/diary` skill in any Git repository with uncommitted changes. For example:

```text
Use the /diary skill to record today's work.
```

The skill will:

- inspect `git status --short`
- inspect `git diff --stat HEAD` and `git diff HEAD`
- summarize the work in one line item
- create `diaries/DD-MM-YYYY.md` if needed
- append the new record without rewriting older entries

## Repository layout

```text
plugin.json
skills/diary/SKILL.md
skills/diary/scripts/append-diary-entry.sh
```

The bundled script mirrors the append logic used by the skill and can be inspected or reused when needed.

## Requirements

- Git must be available in the active repository
- The target workspace must be inside a Git repository
- The skill only records uncommitted work; it does not stage, commit, or discard changes

## License

MIT
