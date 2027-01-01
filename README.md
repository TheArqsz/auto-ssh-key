```
┌─┐┬ ┬┌┬┐┌─┐   ┌─┐┌─┐┬ ┬   ┬┌─┌─┐┬ ┬
├─┤│ │ │ │ │───└─┐└─┐├─┤───├┴┐├┤ └┬┘
┴ ┴└─┘ ┴ └─┘   └─┘└─┘┴ ┴   ┴ ┴└─┘ ┴ 
```

# auto-ssh-key
Automatically create ssh keys and upload them to remote server via password-based ssh connection or using your old SSH key.

## Usage

```bash
./auto-ssh-key.sh -u USER -p -i IP...
```
or
```bash
./auto-ssh-key.sh -u USER --key myprivatekey_id_rsa -i IP...
```
### Mandatory arguments:
| Argument | Definition |
| :-------------: | :-------------: |
| `-u`, `--user` | Specifies username |
| `-i`, `--ip` | Specifies IP or domain |
| `-p`, `--password` | Prompt for ssh password |
OR
| `--key` | Specifies existing SSH key |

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
