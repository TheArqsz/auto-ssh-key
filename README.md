```
┌─┐┬ ┬┌┬┐┌─┐   ┌─┐┌─┐┬ ┬   ┬┌─┌─┐┬ ┬
├─┤│ │ │ │ │───└─┐└─┐├─┤───├┴┐├┤ └┬┘
┴ ┴└─┘ ┴ └─┘   └─┘└─┘┴ ┴   ┴ ┴└─┘ ┴ 
```

# auto-ssh-key

Creates an SSH key and installs it on a remote server. It logs in with your password or with a key you already have.

## Usage

```bash
./auto-ssh-key.sh -u USER -i IP -p
./auto-ssh-key.sh -u USER -i IP --key ~/.ssh/old_key
```

You need bash and the OpenSSH client. `-p` also needs `sshpass`.

## Options

| Option | What it does | Default |
| --- | --- | --- |
| `-u`, `--user` | Username on the server | required |
| `-i`, `--ip` | IP or domain | required |
| `-p`, `--password` | Ask for the SSH password | this or `--key` |
| `--key` | Log in with an existing key | this or `-p` |
| `-s`, `--port` | SSH port | 22 |
| `-f`, `--file` | Name of the new key file | `<timestamp>_id_<type>` |
| `-t`, `--type` | Key type | `ecdsa` |
| `-b`, `--bytes` | Key size in bits | 384 for ecdsa, otherwise the `ssh-keygen` default |
| `-l`, `--logs` | Append errors to this file and keep it | `auto-ssh-key.sh.log`, removed on success |
| `--no-passphrase` | Create the key without a passphrase | `ssh-keygen` asks for one |
| `--accept-new-host-key` | Trust an unknown server without asking | asks |
| `--no-prune` | Keep the new key files if copying fails, and the `.pub` file if it succeeds | off |
| `-h`, `--help` | Show help | |
