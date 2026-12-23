# Platform deployment

Ansible deploys Infisical, then doco-cd, so neither depends on the GitOps layer
it supports.

| Layer | Owner | Contains |
| --- | --- | --- |
| 0. Host | Ansible | Debian, Podman, networks, NFS |
| 1. Platform | Ansible | Infisical, then doco-cd |
| 2. Apps | doco-cd | Traefik, monitoring, media, and the rest |

Ansible installs doco-cd once. After that, doco-cd updates itself from
`src/platform/doco-cd/compose.yaml` on `main`.

## Set up once

Infisical starts empty on Postgres 19, in its own folder. The old database stays
in `/condolab-data-zfs/databases/infisical/postgres`.

The machine identity doco-cd signs in with can only be created once Infisical is
running, so the setup has separate steps.

### 1. Prepare the secrets

1. Save every secret from the old Infisical outside the MS-01, along with the
   old `.env` file. The backup of the old database is unreadable without it.
2. From `src/infrastructure/ansible`, create the vault file. Fill in
   `vault_infisical_env` with new values and leave `vault_doco_client_secret`
   empty:

   ```bash
   cp inventory/group_vars/all/vault.yml.example inventory/group_vars/all/vault.yml
   ansible-vault encrypt inventory/group_vars/all/vault.yml
   ansible-vault edit inventory/group_vars/all/vault.yml
   ```

### 2. Set up the host

Run `just ansible-ms01`. Read
[Replace Docker with Podman](#replace-docker-with-podman) first if Docker is
running.

### 3. Start Infisical

Run `just infisical-ms01`. It ends by printing the next steps, including the
tunnel command with the right address.

### 4. Add the secrets and the doco-cd identity

1. Traefik is not running yet, so open Infisical through an SSH tunnel. Keep
   this running and go to `http://localhost:8080`:

   ```bash
   ip=$(ssh william@192.168.0.7 "docker inspect infisical --format '{{.NetworkSettings.Networks.infisical_infisical.IPAddress}}'")
   ssh -N -L 8080:$ip:8080 william@192.168.0.7
   ```

2. Create the admin account and a project, then add the secrets.
3. Create a machine identity with Universal Auth and read-only access to the
   project. Note its client ID and client secret.
4. Put the client ID in `src/platform/doco-cd/compose.yaml` and merge it to
   `main`. It is not a secret. doco-cd reads its configuration from `main`.
5. Put the client secret in `vault_doco_client_secret`.

### 5. Start doco-cd

Run `just doco-cd-ms01`, then check `docker compose -p doco-cd logs` on the host.

## Replace Docker with Podman

The bootstrap installs Podman as root and serves its Docker-compatible API at
`/run/docker.sock`. The `docker` and `docker compose` commands keep working.

If Docker Engine is installed, the bootstrap removes it. That stops its
containers, and none of them come back until you deploy them again.

Before the switch:

- Save the secrets of every stack outside Infisical. The public Infisical
  address needs Traefik, which will be stopped.
- Move container-to-container traffic off the `ipvlan` network. Podman does not
  resolve container names there. This affects KaraKeep to Ollama and any
  connection inside the media stack that uses a container name.

Then run the bootstrap:

```bash
just ansible-ms01
```

Deploy Infisical and doco-cd next, then Traefik, then the other stacks one at a
time.

Docker Engine, its containers, images, and volumes are deleted, so there is no
way back to Docker. Data in host folders is kept. The `docker` command stays
because Ansible needs it, but it talks to Podman.

Use `podman ps -a` to list the containers and their health. The Docker command
does not show the health of Podman containers.

## Update

- **Infisical:** merge the new version, pull `main`, and run
  `just infisical-ms01`. The role backs up the database first.
- **doco-cd:** merge the new version. It replaces itself and restores the old
  container if the new one is not healthy.

Backups are written to `/condolab-data-zfs/backups/infisical` on every run and
are not removed automatically.

## Recover

- **First Infisical start failed:** fix the cause, remove the containers with
  `docker compose -p infisical down` on the host, then run `just infisical-ms01`
  again. The data folders are kept.
- **Failed Infisical update:** an older version cannot use a database that a
  newer one has already changed. Restore the backup taken before the update,
  then deploy the older version.
- **Broken doco-cd:** revert the version on `main`, pull, run
  `docker compose -p doco-cd rm -sf` on the host, then run `just doco-cd-ms01`. Keep the
  `doco-cd_data` volume.
- **Rebuilt host:** restore `/condolab-data-zfs/databases/infisical/postgres-19`
  before running the platform role. The doco-cd machine identity is stored in
  that database.

## Related docs

- [MS-01 Ansible bootstrap](ms-01-ansible-bootstrap.md)
- [Infisical Compose stack](infisical-compose-stack.md)
