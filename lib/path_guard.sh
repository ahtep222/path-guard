#!/usr/bin/env bash
# Shared helpers for PATH Guard.

pg_trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

pg_load_config() {
  local file="$1"
  local line key value
  [ -f "$file" ] || return 2
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"
    line="$(pg_trim "$line")"
    [ -n "$line" ] || continue
    case "$line" in
      *:*) ;;
      *) return 2 ;;
    esac
    key="$(pg_trim "${line%%:*}")"
    value="$(pg_trim "${line#*:}")"
    case "$key" in
      dedupe) PG_DEDUPE="$value" ;;
      warn_missing) PG_WARN_MISSING="$value" ;;
      strict) PG_STRICT="$value" ;;
      report) PG_REPORT="$value" ;;
      *) ;;
    esac
  done < "$file"
  return 0
}

pg_is_true() {
  case "${1:-}" in
    1|true|TRUE|yes|YES|on|ON) return 0 ;;
    *) return 1 ;;
  esac
}

pg_dedupe_path() {
  local input="$1"
  local entry result=""
  local -a seen=()
  local -a parts=()
  IFS=':' read -r -a parts <<< "$input" || true
  for entry in "${parts[@]}"; do
    [ -n "$entry" ] || continue
    case " ${seen[*]} " in
      *" $entry "*) continue ;;
    esac
    seen+=("$entry")
    if [ -n "$result" ]; then
      result="${result}:${entry}"
    else
      result="$entry"
    fi
  done
  printf '%s' "$result"
}

pg_count_entries() {
  local input="$1"
  local entry count=0
  local -a parts=()
  IFS=':' read -r -a parts <<< "$input" || true
  for entry in "${parts[@]}"; do
    [ -n "$entry" ] || continue
    count=$((count + 1))
  done
  printf '%s' "$count"
}

pg_missing_entries() {
  local input="$1"
  local entry
  local -a parts=()
  IFS=':' read -r -a parts <<< "$input" || true
  for entry in "${parts[@]}"; do
    [ -n "$entry" ] || continue
    if [ ! -d "$entry" ]; then
      printf '%s\n' "$entry"
    fi
  done
}

pg_missing_count() {
  local input="$1"
  local entry count=0
  while IFS= read -r entry; do
    [ -n "$entry" ] && count=$((count + 1))
  done < <(pg_missing_entries "$input")
  printf '%s' "$count"
}
