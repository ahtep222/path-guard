#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/path_guard.sh
. "$ROOT_DIR/lib/path_guard.sh"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PASS=0
FAIL=0

check_equal() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL %s\nexpected: %s\nactual:   %s\n' "$label" "$expected" "$actual" >&2
  fi
}

check_contains() {
  local label="$1" needle="$2" haystack="$3"
  case "$haystack" in
    *"$needle"*)
      PASS=$((PASS + 1))
      ;;
    *)
      FAIL=$((FAIL + 1))
      printf 'FAIL %s\nmissing: %s\n' "$label" "$needle" >&2
      ;;
  esac
}

check_equal "dedupe keeps first order" "/a:/b:/c" "$(pg_dedupe_path "/a:/b:/a:/c:/b")"
check_equal "empty entries dropped" "/a:/b" "$(pg_dedupe_path ":/a::/b:")"
check_equal "count includes repeats" "4" "$(pg_count_entries "/a:/b:/a:/b")"
check_equal "unique count after dedupe" "2" "$(pg_count_entries "$(pg_dedupe_path "/a:/b:/a:/b")")"

mkdir -p "$TMP_DIR/existing"
check_equal "missing count finds absent dirs" "2" "$(pg_missing_count "$TMP_DIR/existing:/no/such/one:/no/such/two")"

cat > "$TMP_DIR/path-guard.yml" <<'YAML'
dedupe: true
warn_missing: false
strict: true
report: path
YAML

PG_DEDUPE="true"
PG_WARN_MISSING="true"
PG_STRICT="false"
PG_REPORT="summary"
pg_load_config "$TMP_DIR/path-guard.yml"
check_equal "config dedupe" "true" "$PG_DEDUPE"
check_equal "config warn_missing" "false" "$PG_WARN_MISSING"
check_equal "config strict" "true" "$PG_STRICT"
check_equal "config report" "path" "$PG_REPORT"

OUTPUT="$("$ROOT_DIR/bin/path-guard.sh" --config "$TMP_DIR/path-guard.yml" --path "$TMP_DIR/existing:/no/such/one:/no/such/one" 2>&1)"
STATUS=$?
check_equal "strict exit status" "1" "$STATUS"
check_equal "path report output" "$TMP_DIR/existing:/no/such/one" "$OUTPUT"

OUTPUT="$("$ROOT_DIR/bin/path-guard.sh" --config "$TMP_DIR/path-guard.yml" --path "$TMP_DIR/existing:/no/such/one" --report summary 2>&1)"
STATUS=$?
check_contains "summary has duplicate count" "duplicates=1" "$OUTPUT"
check_equal "summary status" "1" "$STATUS"

printf 'pass=%s fail=%s\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
