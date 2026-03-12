#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 <timestamp> <what> <summary> <duration>" >&2
  exit 1
fi

repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Error: current workspace is not inside a Git repository." >&2
  exit 1
}

sanitize_field() {
  local value="$1"

  value="${value//$'\r'/ }"
  value="${value//$'\n'/ }"
  value="${value//|/-}"

  while [[ "$value" == *"  "* ]]; do
    value="${value//  / }"
  done

  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"

  printf '%s' "$value"
}

timestamp="$(sanitize_field "$1")"
what="$(sanitize_field "$2")"
summary="$(sanitize_field "$3")"
duration="$(sanitize_field "$4")"

if [[ -z "$timestamp" || -z "$what" || -z "$summary" || -z "$duration" ]]; then
  echo "Error: all diary fields must be non-empty." >&2
  exit 1
fi

diary_dir="$repo_root/diaries"
diary_file="$diary_dir/$(date +%d-%m-%Y).md"

mkdir -p "$diary_dir"

if [[ ! -f "$diary_file" ]]; then
  {
    printf '|TIMESTAMP|WHAT|ONE_PARAGRAPH_SUMMARY|TIME_THIS_WOULD_LIKELY_TAKE|\n'
    printf '|---|---|---|---|\n'
  } > "$diary_file"
fi

row="|$timestamp|$what|$summary|$duration|"

printf '%s\n' "$row" >> "$diary_file"
printf 'Appended %s\n%s\n' "$diary_file" "$row"
