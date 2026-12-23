# Plex Compose stack

This is the media server step for Condolab.

## Goal

Stand up Plex using the NAS-backed Movies and TV libraries while keeping Plex
configuration and temporary transcode data on the Docker host.

## Stack location

- `src/apps/plex/`

## Included behavior

- mounts Movies from `/mnt/Media/Movies`
- mounts TV shows from `/mnt/Media/TV Shows`
- stores Plex config under `/condolab-data-zfs/apps/plex/config`
- stores transcode scratch data under `/condolab-data-zfs/apps/plex/transcode`
- routes Plex through Traefik as `https://plex.zinkzone.tech`
- keeps direct port `32400` available for Plex-native clients that expect it

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Storage notes

- the large media library stays on the NAS through `/mnt/Media`
- Plex config stays local so metadata and database files are fast to access
- transcode data stays local because it is temporary working data rather than
  library data worth replicating

## Intel iGPU notes

- this stack mounts `/dev/dri` so Plex can use Intel Quick Sync on the MS-01
- set `group_add` in `compose.yaml` to the host group IDs from:

  ```bash
  getent group video render
  ```

- after startup, enable hardware acceleration in the Plex UI under transcoder
  settings and verify active transcodes show `(hw)`

## Related docs

- [MS-01 Ansible bootstrap](ms-01-ansible-bootstrap.md)
- [Traefik Compose stack](traefik-compose-stack.md)
- [Monitoring Compose stack](monitoring-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
