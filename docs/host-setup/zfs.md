# ZFS

The MS-01 keeps all app data, databases, and Infisical backups on the pool `condolab`, a
mirror of two drives at `/condolab-data-zfs`. Debian is on a separate drive.

The Ansible role `zfs` installs ZFS, imports the pool, and sets its options, folders, and
snapshots. The values are in `src/infrastructure/ansible/inventory/host_vars/ms01-01.yml`.

```bash
just zfs-ms01
```

`just ansible-ms01` does this too, as part of the whole host.

**This restores the setup, not the data.** Snapshots are on the same drives, so they are
not a backup. For that, see [Backup](backup.md).

## Snapshots

Sanoid keeps 24 hourly, 14 daily, and 2 monthly snapshots of every dataset. To get a file
back, copy it from the hidden folder of its dataset:

```bash
zfs list -t snapshot
sudo ls /condolab-data-zfs/apps/.zfs/snapshot/
```

Stop an app before you restore its database, and restore the whole folder.

## Recover

### The server or boot drive failed

The data is still on the two pool drives.

1. [Install Debian](ms-01-debian-13-install.md) on the boot drive. Do not select the pool
   drives in the installer.
2. Run `just zfs-ms01`. It installs ZFS, then stops with `pool was previously in use from
   another system`. This is expected.
3. Check that the old server is off. On the new one, run `sudo zpool import -f condolab`
   once, and repeat step 2.
4. Continue with [Platform deployment](platform-deployment.md).

### One pool drive failed

The mirror keeps running. Replace the drive, then use the names from `zpool status` and
`ls -l /dev/disk/by-id`:

```bash
sudo zpool replace condolab <old drive> /dev/disk/by-id/<new drive>
zpool status
```

### Both pool drives failed

Create an empty pool on two new drives, then [restore the data](backup.md#both-pool-drives-failed). The role
refuses a drive that has anything on it, and never creates a pool without these values:

```bash
cd src/infrastructure/ansible
ansible-playbook playbooks/zfs.yml --limit ms01-01 --ask-vault-pass \
  -e '{"zfs_create_pool": true, "zfs_pool_drives": ["/dev/disk/by-id/<drive 1>", "/dev/disk/by-id/<drive 2>"]}'
```

## Notes

- the ZFS packages scrub the pool on the second Sunday of each month, and trim it on the
  first
- containers do not start at boot when the pool is not mounted. Otherwise they would start
  with empty folders on the boot drive
- existing data folders keep their owner. The role only creates missing ones
- drive IDs include serial numbers, so do not add them to this repository
