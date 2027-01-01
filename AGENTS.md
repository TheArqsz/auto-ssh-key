# AGENTS.md

`auto-ssh-key.sh` is a single bash script. It creates an SSH key and installs it on a remote server, logging in with either a password or an existing key.

## What it does

1. Checks the server's host key before sending anything.
2. Logs in to confirm the password or existing key works.
3. Creates a new key (ECDSA P-384 with a passphrase by default).
4. Copies the public key to the server with `ssh-copy-id`.
5. Logs in with the new key to confirm it works.

## Files

- `auto-ssh-key.sh`: the whole tool
- `README.md`: usage and options
- `.github/workflows/validate-script.yml`: lints the script and runs it against a test SSH server

## Changing the script

- Run `bash -n auto-ssh-key.sh` and `shellcheck auto-ssh-key.sh`.
- When you change an option, update both `help()` and the README.
- Delete only key files that the current run created.
- Never turn off host key checking or put the password on the command line.
