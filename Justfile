set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

ansible_dir := "src/infrastructure/ansible"
ms01_user := "william"
ms01_pubkey := if env_var_or_default("HOME", "") == "" { "~/.ssh/id_rsa.pub" } else { env_var("HOME") + "/.ssh/id_rsa.pub" }

default:
    @just --list

# Show available recipes.
help:
    @just --list

# Confirm the local toolchain needed for this repository wrapper.
doctor:
    @command -v just >/dev/null
    @just --version
    @git --version

# Show the current source layout.
src:
    @ls "src"

# Create a docs directory if it does not exist yet.
init-docs:
    @mkdir -p "docs"

# Print a starter template for adding project-specific recipes.
template:
    @printf '%s\n' 'Add recipes here, for example:' '' 'build:' '    npm run build' '' 'test:' '    npm test'

# Print the MS01 connection host from the Ansible inventory source of truth.
ms01-host:
    @python3 -c 'from pathlib import Path; line = next(line for line in Path("{{ansible_dir}}/inventory/host_vars/ms01-01.yml").read_text().splitlines() if line.startswith("ansible_host:")); print(line.split(":", 1)[1].strip())'

# Trust the current SSH host key for MS01 before Ansible's non-interactive SSH connection.
trust-ms01-host-key:
    @mkdir -p "$HOME/.ssh"
    @chmod 700 "$HOME/.ssh"
    @touch "$HOME/.ssh/known_hosts"
    @chmod 600 "$HOME/.ssh/known_hosts"
    @host="$(just ms01-host)" && (ssh-keygen -F "$host" >/dev/null || ssh-keyscan -H "$host" >> "$HOME/.ssh/known_hosts")

# Trust the current SSH host key for the Raspberry Pi, if doco-cd deploys to it.
trust-dns-server-host-key: trust-ms01-host-key
    @! grep -q '^platform_doco_cd_remote_enabled: true' {{ansible_dir}}/inventory/host_vars/ms01-01.yml || (host="$(sed -n 's/^ansible_host: *//p' {{ansible_dir}}/inventory/host_vars/dns-server.yml)" && ssh-keygen -F "$host" >/dev/null || ssh-keyscan -H "$host" >> "$HOME/.ssh/known_hosts")

# Step 1: set up the ms01 host and Podman.
ansible-ms01: (_playbook-ms01 "bootstrap")

# Set up only ZFS and its snapshots. Step 1 does this too.
zfs-ms01: (_playbook-ms01 "zfs")

# Set up only the check that tells if ms01 needs a restart. Step 1 does this too.
restart-check-ms01: (_playbook-ms01 "restart-check")

# Set up the backup to the NAS, after doco-cd. The first run also makes a backup.
backup-ms01: (_playbook-ms01 "backup")

# Step 2: deploy or update Infisical, then print how to set up doco-cd.
infisical-ms01: (_playbook-ms01 "infisical")

# Step 3: install doco-cd on ms01 and connect it to the Raspberry Pi. Run it again after the Pi is reinstalled.
doco-cd: trust-dns-server-host-key (_playbook-ms01 "doco-cd")

_playbook-ms01 playbook: trust-ms01-host-key
    @cd {{ansible_dir}} && ANSIBLE_CONFIG=ansible.cfg ansible-galaxy collection install -r requirements.yml && ANSIBLE_CONFIG=ansible.cfg ansible-playbook -i inventory/hosts.yml playbooks/{{playbook}}.yml --limit ms01-01 --ask-vault-pass

# Set up the Raspberry Pi and Podman. Run it again to install all updates.
ansible-dns-server: trust-dns-server-host-key
    @cd {{ansible_dir}} && ANSIBLE_CONFIG=ansible.cfg ansible-galaxy collection install -r requirements.yml && ANSIBLE_CONFIG=ansible.cfg ansible-playbook -i inventory/hosts.yml playbooks/dns.yml --limit dns-server --ask-vault-pass

# Install a local public key for passwordless SSH to MS01.
copy-ssh-id-ms01 user=ms01_user pubkey=ms01_pubkey:
    @test -f "{{pubkey}}"
    @host="$(just ms01-host)" && ssh-copy-id -i "{{pubkey}}" "{{user}}@$host"

# Run Terraform for Cloudflare with secrets from Infisical, for example: just cloudflare plan
cloudflare *args="plan":
    @cd src/infrastructure/terraform/cloudflare && infisical run --domain=https://secrets.zinkzone.tech --projectId=220542ec-fbad-4999-94f9-b493efec476b --env=prod -- ./run.sh {{args}}
