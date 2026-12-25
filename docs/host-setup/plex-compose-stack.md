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
- runs on [its own network](traefik-compose-stack.md#public-apps), because it can be
  reached from the internet. It cannot reach the home network or other apps

## Access

| From | Address |
| --- | --- |
| Home and VPN | `https://plex.zinkzone.tech` or `http://192.168.0.7:32400` |
| Internet | A port on the router that goes to `192.168.0.7:32400`. Sign in with a Plex account |
| Seerr | `plex.zinkzone.tech`, port `443`, with SSL |

Plex only knows its own container address, so tell it the others under **Settings >
Network**, with **Show Advanced** on:

- **Custom server access URLs:** `https://plex.zinkzone.tech:443,http://192.168.0.7:32400`.
  Without it, devices at home connect through the internet.
- **LAN Networks:** `192.168.0.0/255.255.0.0`. Without it, devices at home count as
  remote, with a lower quality.

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Storage notes

- the large media library stays on the NAS through `/mnt/Media`. The MS-01 mounts it, so
  Plex does not need to reach the NAS itself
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
