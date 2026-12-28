# Backup

The MS-01 backs itself up to the NAS every night at 3:00 with
[Restic](https://restic.readthedocs.io). Each backup only saves what changed, and is
encrypted.

| Part | Value |
| --- | --- |
| Where | `Backups/MS-01/restic` on the NAS |
| What | The ZFS pool, an export of every Postgres database, and `/opt/condolab` |
| Left out | Ollama models, and the Plex cache and transcodes |
| Kept | 7 daily, 4 weekly, and 6 monthly backups |
| Check | Every Sunday at 5:00, with 5% of the data |

The values are in `src/infrastructure/ansible/roles/backup/defaults/main.yml`. A new app or
Postgres database on the pool is included without changes.

Grafana sends an alert when a backup or check fails, or did not run.

**The NAS is in the same home as the MS-01**, so this does not protect against fire or theft.
Media on the NAS is not included.

## Set up

1. Create a password with `openssl rand -hex 32`, and save it in your password manager.
   **Without it, the backups cannot be read.**
2. Add it to the vault as `vault_restic_password`:

   ```bash
   cd src/infrastructure/ansible
   ansible-vault edit inventory/group_vars/all/vault.yml
   ```

3. Save the Ansible Vault password and a copy of `vault.yml` in your password manager too.
4. Run `just backup-ms01`. The first run also makes a backup and checks it.

## Use

Run these on the MS-01. `restic-ms01` is Restic with the right repository and password.

```bash
sudo restic-ms01 snapshots                  # list the backups
sudo systemctl start condolab-backup        # back up now
journalctl -u condolab-backup               # see what happened
systemctl list-timers 'condolab-backup*'    # see when it runs next
```

## Restore

In a backup, the pool is at `/var/lib/condolab-backup/data`, and the exports of the
databases are at `/var/lib/condolab-backup/dumps`. For a file from the last days, a
[ZFS snapshot](zfs.md#snapshots) is faster.

### A file or folder

```bash
sudo restic-ms01 find travel.db
sudo restic-ms01 restore latest:/var/lib/condolab-backup/data/apps/trek/data --target /root/restore
```

Use an ID from `snapshots` instead of `latest` for an older backup. Stop the app before you
copy its files back with `sudo cp -a`.

### A database

This replaces the data in the database. Stop the app first, but not its database. For `n8n`:

```bash
sudo restic-ms01 dump latest /var/lib/condolab-backup/dumps/n8n-db.dump | \
  docker exec -i n8n-db sh -c 'pg_restore --username="$POSTGRES_USER" --dbname="$POSTGRES_DB" --clean --if-exists'
```

### Both pool drives failed

This also restores to a new server. Install Debian on it first, and get `vault.yml` and its
password from your password manager.

1. Create an empty pool, as described in [ZFS](zfs.md#both-pool-drives-failed).
2. Run `just ansible-ms01`, then `just backup-ms01`. It finds the backups on the NAS, and
   does not make a new one.
3. Restore the pool before you start any app:

   ```bash
   sudo systemctl stop condolab-backup.timer
   sudo restic-ms01 snapshots
   sudo restic-ms01 restore <id>:/var/lib/condolab-backup/data --target /condolab-data-zfs
   ```

4. Continue with step 3 of [Platform deployment](platform-deployment.md#3-start-infisical).
   The secrets and the doco-cd identity are in the restored database, so skip step 4.
5. Download the Ollama models again, and run `sudo systemctl start condolab-backup.timer`.

## Notes

- the backup reads a ZFS snapshot, so apps keep running and all files are from the same
  moment
- if an export fails, the files are still backed up, and the alert is sent
- nothing is written when the NAS is not mounted
- the MS-01 can also delete its backups. Snapshots of the `Backups` share on the NAS protect
  against that
