#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=../lib/path_guard.sh
. "$ROOT_DIR/lib/path_guard.sh"

PG_CONFIG="$ROOT_DIR/config/path-guard.yml"
PG_INPUT="${PATH:-}"
PG_DEDUPE="true"
PG_WARN_MISSING="true"
PG_STRICT="false"
PG_REPORT="summary"

usage() {
  cat <<'EOF'
Usage: path-guard.sh [options]

Options:
  --path VALUE          PATH value to inspect (default: current PATH)
  --config FILE         YAML policy file
  --report MODE         summary or path (default: summary)
  --no-dedupe           Keep duplicate entries
  --no-warn-missing     Skip missing-directory checks
  --strict              Exit 1 when missing directories are found
  --help                Show this help
EOF
}

fail() {
  printf 'path-guard: %s\n' "$1" >&2
  exit 2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --path)
      [ "$#" -ge 2 ] || fail "missing value for --path"
      PG_INPUT="$2"
      shift 2
      ;;
    --config)
      [ "$#" -ge 2 ] || fail "missing value for --config"
      PG_CONFIG="$2"
      shift 2
      ;;
    --report)
      [ "$#" -ge 2 ] || fail "missing value for --report"
      PG_REPORT="$2"
      shift 2
      ;;
    --no-dedupe)
      PG_DEDUPE="false"
      shift
      ;;
    --no-warn-missing)
      PG_WARN_MISSING="false"
      shift
      ;;
    --strict)
      PG_STRICT="true"
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      fail "unknown option: $1"
      ;;
  esac
done

if [ -f "$PG_CONFIG" ]; then
  pg_load_config "$PG_CONFIG" || fail "cannot read config: $PG_CONFIG"
fi

case "$PG_REPORT" in
  summary|path) ;;
  *) fail "invalid report mode: $PG_REPORT" ;;
esac

if pg_is_true "$PG_DEDUPE"; then
  CLEAN_PATH="$(pg_dedupe_path "$PG_INPUT")"
else
  CLEAN_PATH="$PG_INPUT"
fi

ENTRIES="$(pg_count_entries "$PG_INPUT")"
UNIQUE="$(pg_count_entries "$CLEAN_PATH")"
DUPLICATES=$((ENTRIES - UNIQUE))

MISSING=0
if pg_is_true "$PG_WARN_MISSING"; then
  MISSING="$(pg_missing_count "$PG_INPUT")"
fi

if [ "$PG_REPORT" = "path" ]; then
  printf '%s\n' "$CLEAN_PATH"
else
  printf 'path_entries=%s unique=%s duplicates=%s missing=%s\n' "$ENTRIES" "$UNIQUE" "$DUPLICATES" "$MISSING"
fi

if pg_is_true "$PG_STRICT" && [ "$MISSING" -gt 0 ]; then
  exit 1
fi
exit 0
