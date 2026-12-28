# Ansible

Minimal bootstrap for the MS01 Debian host.

## Current scope

The bootstrap currently does these things:

1. set the timezone from variables
2. upgrade distribution packages
3. upgrade operating system packages
4. install baseline packages, and turn on security updates
5. mount configured NFS shares
6. install an optional Z-Wave udev rule
7. install the Infisical CLI on hosts that enable it
8. install Podman, with the Docker CLI and Compose, on hosts that enable it
9. deploy Infisical, then doco-cd
10. set up [ZFS](../../../docs/host-setup/zfs.md), before everything else
11. back up to the NAS with [Restic](../../../docs/host-setup/backup.md)

## Inventory

The MS01 host is defined in `inventory/hosts.yml` under the `homelab` group. The
Raspberry Pi is in the `dns` group and has its own playbook, `playbooks/dns.yml`. See
[DNS server on Debian 13](../../../docs/host-setup/dns-server-debian-13.md).

Use `inventory/group_vars/` and `inventory/host_vars/` as the canonical variable
tree for this inventory.

Set the correct values before running:

- `ansible_host`
- `ansible_user`
- `timezone`

Podman is opt-in per host. For the MS01 host it is enabled in
`inventory/group_vars/homelab.yml`.

The Infisical CLI is also opt-in per host group. For the MS01 host it is
enabled in `inventory/group_vars/homelab.yml`.

The default package list is defined in `inventory/group_vars/homelab.yml`.

## Run

```bash
cd src/infrastructure/ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook playbooks/bootstrap.yml --ask-vault-pass
```

From the repository root, the same setup runs as three steps: `just ansible-ms01`,
`just infisical-ms01`, and `just doco-cd`. See
[Platform deployment](../../../docs/host-setup/platform-deployment.md) before the
first run.

## Infisical CLI after bootstrap

Point the CLI at the self-hosted instance:

```bash
infisical login --domain=https://secrets.zinkzone.tech
infisical init
```

Run `infisical init` in the working directory after login so the CLI knows
which project and environment to use there.

For non-interactive use, inject secrets into a process instead of storing them
in tracked files:

```bash
infisical run --domain=https://secrets.zinkzone.tech \
  --env=dev -- docker compose up -d
```

Use exact environment variable names for secrets, such as
`CF_DNS_API_TOKEN`, so Compose and Traefik do not need extra mapping.
