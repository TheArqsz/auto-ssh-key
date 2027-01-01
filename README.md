```
┌─┐┬ ┬┌┬┐┌─┐   ┌─┐┌─┐┬ ┬   ┬┌─┌─┐┬ ┬
├─┤│ │ │ │ │───└─┐└─┐├─┤───├┴┐├┤ └┬┘
┴ ┴└─┘ ┴ └─┘   └─┘└─┘┴ ┴   ┴ ┴└─┘ ┴ 
```

# auto-ssh-key
Automatically create ssh keys and upload them to remote server via password-based ssh connection or using your old SSH key.

## Usage

```bash
./auto-ssh-key.sh -u USER -p -i IP
```
or
```bash
./auto-ssh-key.sh -u USER --key myprivatekey_id_rsa -i IP
```
### Mandatory arguments:
| Argument | Definition |
| :-------------: | :-------------: |
| `-u`, `--user` | Specifies username |
| `-i`, `--ip` | Specifies IP or domain |
| `-p`, `--password` | Prompt for ssh password (or use `--key`) |
| `--key` | Specifies existing SSH key (or use `-p`) |

### Requirements
- bash
- OpenSSH client (`ssh`, `ssh-keygen`, `ssh-copy-id`)
- `sshpass`, only for `-p`

### Notes
- An unknown server host key is asked about before anything is sent. `--accept-new-host-key` accepts it without asking. A changed host key is always refused.
- New keys are created with a passphrase prompt by default, and the final login check asks for it again. Use `--no-passphrase` for non-interactive runs; without a terminal the script exits unless it is given.
- The `--key` login check and the final login check ignore `~/.ssh/config` and the ssh agent (`-F /dev/null`, `IdentityAgent=none`). The `-p` login check does not.

### Optional arguments:

| Argument | Definition | Default value |
| :-------------: | :-------------: | :-------------: |
| `-s`, `--port` | Specifies ssh port | 22 |
| `-f`, `--file` | Specifies generated ssh key filename | `current-timestamp_id_TYPE` |
| `-h`, `--help` | Displays help | - |
| `-l`, `--logs` | Specifies error log file, appended to and kept (default is removed on success) | `auto-ssh-key.sh.log` |
| `-t`, `--type` | Specifies type of a SSH key | ecdsa |
| `-b`, `--bytes` | Specifies the number of bits in the key to create | 384 for ecdsa, ssh-keygen default for other types |
| `--no-prune` | Do not remove generated keys if error occured. Do not remove public key if script finished properly | - |
| `--no-passphrase` | Create the key without a passphrase (default: ssh-keygen prompts for one) | - |
| `--accept-new-host-key` | Trust an unknown server host key without asking (a changed key is still refused) | - |
