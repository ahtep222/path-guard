# path-guard

PATH Guard deduplicates PATH entries, reports directories that do not exist, and keeps the cleanup policy in a small YAML file. It is a login-time helper for shell profiles: the command prints either a cleaned path value or a compact summary.

## Quick start

Clone the repository and run the guard against the current PATH.

```sh
git clone https://github.com/ahtep222/path-guard.git
cd path-guard
./bin/path-guard.sh --path "$PATH"
```

The default configuration lives at `config/path-guard.yml`. Pass `--report path` when the output is assigned back to PATH.

## Command line flags

| Flag | Value | Meaning |
| --- | --- | --- |
| `--path` | colon list | Input PATH value; defaults to the current `PATH`. |
| `--config` | file | YAML file with policy keys. |
| `--report` | summary, path | Output a one-line summary or the cleaned path. |
| `--no-dedupe` | none | Keep duplicate entries in the output. |
| `--no-warn-missing` | none | Do not count directories that are absent. |
| `--strict` | none | Exit 1 when missing directories are found. |
| `--help` | none | Print usage text. |

## Configuration

The YAML reader accepts flat `key: value` pairs. Unknown keys are ignored by design so profile snippets remain forward compatible.

```yaml
# config/path-guard.yml
dedupe: true
warn_missing: true
strict: false
report: summary
```

Set `report: path` for login scripts that need a value on stdout. Missing-directory checks are warnings by default; `strict: true` turns them into a non-zero exit for audit jobs.

## Sample input and output

Input with a repeated entry and a missing directory:

```text
/usr/local/bin:/usr/bin:/usr/local/bin:/opt/nginx/bin:/usr/bin
```

Summary mode:

```text
path_entries=5 unique=3 duplicates=2 missing=1
```

Path mode:

```text
/usr/local/bin:/usr/bin:/opt/nginx/bin
```

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Cleanup completed without strict failures. |
| `1` | Strict mode found at least one missing directory. |
| `2` | Usage, configuration, or file error. |

## Tests

The test script uses only Bash and temporary directories.

```sh
./tests/run_tests.sh
```
