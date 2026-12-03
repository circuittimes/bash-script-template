# bash-script-template

A small starter script for Bash that fails early, cleans up after itself and reports where it broke. Copy `template.sh`, rename it, and replace the body of `main`.

The full explanation of each line is in the Circuit Times guide: [Bash scripting tutorial and best practices](https://circuittimes.com/cloud-dev/bash-scripting/).

## What the template does

| Line or block | Why it is there |
|---|---|
| `#!/usr/bin/env bash` | Finds Bash through `PATH`, so the script also runs where Bash is not in `/bin` |
| `set -Eeuo pipefail` | Stops on a failed command, an unset variable or a failed pipeline stage, and lets the `ERR` trap fire inside functions |
| `IFS=$'\n\t'` | Stops word splitting on spaces, which protects file names that contain them |
| `trap cleanup EXIT` | Removes the temporary directory on every exit path and keeps the original exit status |
| `trap ... ERR` | Prints the line number of the command that failed |
| `log`, `debug`, `die` | Send messages to standard error, so standard output stays clean for data |
| `getopts` | Parses `-v` and `-h` and rejects unknown options with exit status 2 |
| `main "$@"` | Keeps all logic in functions and passes the arguments through unchanged |

## Usage

```bash
chmod +x template.sh
./template.sh -v notes.txt
```

Example output:

```
12:36:49 [template.sh] debug: working directory is /tmp/tmp.nNapLgQDWW
12:36:49 [template.sh] notes.txt has 3 lines
```

Exit statuses: `0` on success, `1` when the input file cannot be read, `2` for wrong usage.

## Checks run on this file

- Run with GNU Bash 5.2.21 on Linux: success path, missing argument, unreadable file and `-h`.
- ShellCheck reports no warnings.

Bash 4.4 or later is recommended. The template was not run on the Bash 3.2 that ships with macOS.

## A short checklist for your own scripts

1. Quote every expansion: `"$file"`, `"$@"`, `"${array[@]}"`.
2. Use `[[ ... ]]` for tests and `(( ... ))` for arithmetic.
3. Declare function variables with `local`.
4. Use `mktemp` for temporary files, and remove them in an `EXIT` trap.
5. Put `--` before file name arguments in commands such as `rm` and `mv`.
6. Check commands directly with `if command; then`, not by reading `$?` afterwards.
7. Run ShellCheck before you commit.

## License

MIT. See `LICENSE`.

More guides: [circuittimes.com](https://circuittimes.com/), including the [Linux commands reference](https://circuittimes.com/cloud-dev/linux-commands/).
