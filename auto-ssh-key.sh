#!/usr/bin/env bash
# Bash script that generates ssh key and upload it to remote server
#
# Copyright 2021 TheArqsz

# Print usage of this script
help()
{
   echo "Usage: ./$(basename "$0") -u USER -p -i IP"
   echo "Generate SSH keys and copy them to remote"
   echo
   echo "Mandatory arguments:"
   echo "   -u, --user        Specifies username"
   echo "   -i, --ip          Specifies IP or domain"
   echo "   -p, --password    Prompt for ssh password"
   echo "   Instead of password, you can use existing SSH key"
   echo "   --key             Specifies existing SSH key"
   echo
   echo "Optional arguments:"
   echo "   -s, --port        Specifies ssh port (default: 22)"
   echo "   -f, --file        Specifies generated ssh key filename (default: current-timestamp_id_TYPE)"
   echo "   -h, --help        Displays this help"
   echo "   -l, --logs        Specifies error log file, appended to and kept (default: $(basename "$0").log, removed on success)"
   echo "   -t, --type        Specifies type of a SSH key (default: ecdsa)"
   echo "   -b, --bytes       Specifies the number of bits in the key to create (default: 384 for ecdsa, ssh-keygen default for other types)"
   echo "   --no-prune        Do not remove generated keys if error occured. Do not remove public key if script finished properly"
   echo "   --accept-new-host-key  Trust an unknown server host key without asking (changed keys are still refused)"
   echo "   --no-passphrase   Create the key without a passphrase (default: ssh-keygen prompts for one)"
   echo
}

# Print banner with the name of the script 
banner()
{
cat << EOF

┌─┐┬ ┬┌┬┐┌─┐   ┌─┐┌─┐┬ ┬   ┬┌─┌─┐┬ ┬
├─┤│ │ │ │ │───└─┐└─┐├─┤───├┴┐├┤ └┬┘
┴ ┴└─┘ ┴ └─┘   └─┘└─┘┴ ┴   ┴ ┴└─┘ ┴ 

EOF
}

# Set global variables
username=
ip=
password=
existing_key=
key_name=
ssh_key_bytes=
error_log_file=
log_file=
prune=1
accept_new_host_key=0
keygen_pass=()
ssh_port=22
ssh_key_type=ecdsa
current_timestamp=$(date +"%s")

# Traps
failure() {
	local lineno=$1
	local msg=$2
	if [ "$1" != "0" ] && [ -n "$error_log_file" ]; then
		echo "	> [$(date)] Failed at line $lineno: '$msg'" >> "$error_log_file"
	fi
}
trap 'failure ${LINENO} "$BASH_COMMAND"' ERR

cleanup() {
	if [ "$?" = "0" ] && [ -n "$error_log_file" ] && [ -z "$log_file" ]; then
		echo "Script finished - cleaning logs"
		read -r -p "Press CTRL-C to interrupt cleaning or wait 5 sec to continue" -t 5
      echo
		rm "$error_log_file" 2>/dev/null
	fi
}
trap cleanup EXIT

function ctrl_c() {
	echo
	echo "Interrupting..."
	exit 1
}
trap ctrl_c INT

remove_generated_keys() {
	if [ "$prune" = "1" ] && [ "$keys_created" = "1" ]; then
		echo "Removing generated keys"
		rm -f -- "$key_name" "$key_name.pub"
	fi
}

# Loop that sets arguments for the script
while (($#)); do
	case "$1" in
	   -u|--user|-i|--ip|-s|--port|--key|-f|--file|-l|--logs|-t|--type|-b|--bytes)
	      if (($# < 2)) || [ -z "$2" ]; then
	         echo "Option '$1' requires a non-empty value"
	         exit 1
	      fi;;
	esac
	case "$1" in
	   -h|--help) 
         banner
         help
         exit;;
   	-u|--user)
         username=$2
         shift
         ;;
   	-i|--ip)
         ip=$2
         shift
         ;;
   	-p|--password)
         if ! command -v sshpass &> /dev/null; then
            echo "sshpass could not be found"
            echo "Use: sudo apt install sshpass"
            exit 1
         fi
         echo "WARNING You will be asked for a password - no ouput will be shown."
         IFS= read -r -s -p "Enter password: " password
         echo
         shift 0
         ;;
   	-s|--port)
         ssh_port=$2
         shift
         ;;
   	--key)
         existing_key=$2
         shift
         ;;
   	-f|--file)
         key_name=$2
         shift
         ;;
   	-l|--logs)
         log_file=$2
         shift
         ;;
   	-t|--type)
         ssh_key_type=$2
         shift
         ;;
   	-b|--bytes)
         ssh_key_bytes=$2
         shift
         ;;
   	--no-prune)
         prune=0
         shift 0
         ;;
   	--accept-new-host-key)
         accept_new_host_key=1
         shift 0
         ;;
   	--no-passphrase)
         keygen_pass=(-N '')
         shift 0
         ;;
      *)
         echo "Option '$1' is not recognized"
         echo
         help
         exit 1
         ;;
      esac
      shift
done

error_log_file=$(realpath -m -- "${log_file:-$(basename "$0").log}")
date >> "$error_log_file" || exit 1

if [ -z "$ssh_key_bytes" ] && [ "$ssh_key_type" = ecdsa ]; then ssh_key_bytes=384; fi
key_name=${key_name:-${current_timestamp}_id_${ssh_key_type}}

# Check mandatory arguments
if [ -z "$username" ]; then
   echo "Username cannot be empty - specify username"
   exit 1
fi
if [ -z "$ip" ]; then
   echo "Target cannot be empty - specify IP or domain"
   exit 1
fi
if [ -z "$password" ]; then
   echo "Password is empty - checking if existing key is used"
   if [ -z "$existing_key" ]; then
      echo "SSH key cannot be empty when password is empty - specify SSH key or password"
      exit 1
   fi
fi

if [ ${#keygen_pass[@]} -eq 0 ] && ! { : </dev/tty; } 2>/dev/null && { [ -z "${SSH_ASKPASS:-}" ] || [ -z "${DISPLAY:-}" ]; }; then
   echo "No terminal to enter a key passphrase - run in a terminal or add --no-passphrase"
   exit 1
fi

for file in "$key_name" "$key_name.pub"; do
   if [ -e "$file" ] || [ -L "$file" ]; then
      echo "File $file already exists - choose another name with -f"
      exit 1
   fi
done

# Show banner before the main part of script 
banner

# Verify the server host key before any password or key is sent
if [ "$accept_new_host_key" = "1" ]; then host_key_policy=accept-new; else host_key_policy=ask; fi
probe=$(ssh -o "StrictHostKeyChecking=$host_key_policy" -o PreferredAuthentications=none -o ConnectTimeout=5 "$username@$ip" -p "$ssh_port" exit 2>&1) || true
if [[ $probe == *"Host key verification failed"* ]]; then
   printf '%s\n' "$probe" >> "$error_log_file"
   echo "Host key of $ip is not trusted or has changed - nothing was sent to the server"
   echo "Check logs in $error_log_file"
   exit 1
fi

login_opts=(-F /dev/null -o IdentitiesOnly=yes -o IdentityAgent=none -o PreferredAuthentications=publickey)

# Check if script can connect to ssh server with password
if [ -n "$password" ]; then
   SSHPASS="$password" sshpass -e ssh -o StrictHostKeyChecking=yes -o ConnectTimeout=5 "$username@$ip" -p "$ssh_port" exit 2>>"$error_log_file"
elif [ -n "$existing_key" ]; then
   ssh "${login_opts[@]}" -o "IdentityFile=\"$existing_key\"" -o StrictHostKeyChecking=yes -o ConnectTimeout=5 "$username@$ip" -p "$ssh_port" exit 2>>"$error_log_file"
else
   echo "ERROR"
   exit 1
fi
rc=$?
if [ "$rc" != "0" ]; then
   echo "Cannot confirm that SSH server is working"
   echo "Check your credentials, port or server status"
   echo "Check logs in $error_log_file"
   exit 1
else
   echo "Connected as $username to ssh://$ip:$ssh_port"
   echo
fi

# Generate SSH keys
keys_created=0
ssh-keygen -q -t "$ssh_key_type" ${ssh_key_bytes:+-b "$ssh_key_bytes"} "${keygen_pass[@]}" -f "$key_name" -C "${username}-secret_token" 2>>"$error_log_file"
rc=$?
if [ "$rc" != "0" ]; then
   echo "Cannot generate SSH keys named $key_name"
   echo "Passphrase entry was interrupted or failed, or ssh-keygen reported an error"
   echo "Check logs in $error_log_file"
   exit 1
else
   keys_created=1
   echo "Generated SSH keys - $key_name and ${key_name}.pub"
   echo
fi

# Copy public key to remote server
if [ -n "$password" ]; then
   SSHPASS="$password" sshpass -e ssh-copy-id -f -o StrictHostKeyChecking=yes -p "$ssh_port" -i "${key_name}" "$username@$ip" 2>>"$error_log_file" 1>>"$error_log_file"
elif [ -n "$existing_key" ]; then
   ssh-copy-id -f -o "IdentityFile=\"$existing_key\"" -o StrictHostKeyChecking=yes -p "$ssh_port" -i "${key_name}" "$username@$ip" 2>>"$error_log_file" 1>>"$error_log_file"
else
   echo "ERROR"
   exit 1
fi
rc=$?
if [ "$rc" != "0" ]; then
   echo "Cannot copy public key ${key_name}.pub"
   echo "Check logs in $error_log_file"
   remove_generated_keys
   exit 1
else
   echo "Public key ${key_name}.pub copied successfuly to remote server"
   if [ $prune = "1" ]; then
      echo "Removing public key from local file system"
      rm -f -- "$key_name.pub"
   fi
   echo
fi

# Check if SSH keys are properly set
ssh "${login_opts[@]}" -o StrictHostKeyChecking=yes -o ConnectTimeout=5 -i "$key_name" "$username@$ip" -p "$ssh_port" exit 2>>"$error_log_file"
rc=$?
if [ "$rc" != "0" ]; then
   echo "Cannot connect to SSH server"
   echo "Check logs in $error_log_file"
   echo "Private key $key_name was kept - its public key is still in the remote authorized_keys"
   exit 1
else
   echo "SSH keys are working properly"
   echo
   echo "Your SSH key:  "
   echo "   ${key_name}"
   echo
   echo "You can log in to you server with:"
   echo "   ssh -p ${ssh_port} -i ${key_name} ${username}@${ip}"
fi
