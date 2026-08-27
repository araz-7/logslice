# logslice

`logslice` filters log files by a half-open time window and writes matching lines to stdout or a file. It reads ISO-8601 UTC timestamps or epoch seconds and uses only bash and awk.

## Quick start

Clone and run from the repository:

```sh
git clone https://github.com/araz-7/logslice.git
cd logslice
bin/logslice --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --input hooks.log
```

The window includes the start boundary and excludes the end boundary. Input defaults to stdin; output defaults to stdout.

## How it works

- `bin/logslice` validates options and chooses a timestamp mode from the two boundaries.
- Both boundaries must be epoch seconds (`1719837600`) or ISO-8601 UTC (`2025-03-01T10:00:00Z`).
- `lib/timewindow.sh` holds boundary detection and validation helpers.
- `awk` scans the input once and compares the leading timestamp on each line.
- Lines without a leading timestamp are dropped unless `--keep-unmatched` is set.
- Output files are written through a temporary file and moved into place.

## Options

| Flag | Default | Purpose |
| --- | --- | --- |
| `--from VALUE` | required | Inclusive start time |
| `--to VALUE` | required | Exclusive end time |
| `--input PATH` | stdin | Log file to read |
| `--output PATH` | stdout | Destination file |
| `--keep-unmatched` | off | Keep lines without a leading timestamp |
| `--help` | | Print usage and exit |

Exit codes: `0` for a completed slice, `2` for invalid arguments, unreadable input, or a window where `--from` is not earlier than `--to`.

## Output and examples

Given a git hook log:

```text
2025-03-01T10:14:02Z pre-commit ok 42ms
2025-03-01T10:52:11Z pre-push skipped
2025-03-01T11:00:00Z post-merge ok 8ms
no timestamp on this line
```

This command returns the first two lines:

```sh
bin/logslice --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --input hooks.log
```

Epoch mode uses the same half-open comparison:

```sh
bin/logslice --from 1740823200 --to 1740826800 --input hooks.log --output slice.log
```

## Project layout

```text
bin/logslice        command entry point
lib/timewindow.sh   boundary helpers
tests/run.sh        regression tests
```

## Development and tests

```sh
bash -n bin/logslice lib/timewindow.sh tests/run.sh
shellcheck -S error bin/logslice lib/timewindow.sh tests/run.sh
bash tests/run.sh
```

## Limitations and license

Timestamps must be the first field on each line. ISO values are compared as normalized UTC strings, so offsets such as `+02:00` are not supported. See `LICENSE`.
