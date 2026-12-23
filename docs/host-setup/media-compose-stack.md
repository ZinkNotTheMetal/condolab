# Media Compose stack

This is the media automation step for the condo lab.

## Goal

Stand up one media stack that handles downloads, indexers, automation, and
requests with a shared filesystem layout that works cleanly with the NAS-backed
media library.

## Stack location

The stack definition lives in:

- `src/apps/media/`

## Included services

- `Sonarr` for TV automation
- `Radarr` for movie automation
- `Prowlarr` for indexer management
- `FlareSolverr` for compatible indexer access
- `Seerr` for user requests

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Access pattern

- `Sonarr` is routed through Traefik as `https://sonarr.zinkzone.tech`
- `Radarr` is routed through Traefik as `https://radarr.zinkzone.tech`
- `Prowlarr` is routed through Traefik as `https://prowlarr.zinkzone.tech`
- `Seerr` is routed through Traefik as `https://seerr.zinkzone.tech`
- `FlareSolverr` has no web page. Prowlarr reaches it at
  `http://192.168.200.9:8191`
- Sonarr, Radarr, and Prowlarr reach qBittorrent at
  `https://qbittorrent.zinkzone.tech`
- each app also has its own address, listed in
  [Apps](../../src/apps/README.md)

## Filesystem expectations

- downloads: `/mnt/Files/Torrent-Data`
- movies: `/mnt/Media/Movies`
- TV shows: `/mnt/Media/TV Shows`
- local app configs: `/condolab-data-zfs/apps/media/<service>/config`

Keep the same downloads path visible to qBittorrent, Sonarr, and Radarr so the
automation workflow can import completed files without path remapping.

## Related docs

- [qBittorrent VPN Compose stack](qbittorrent-compose-stack.md)
- [Plex Compose stack](plex-compose-stack.md)
- [Monitoring Compose stack](monitoring-compose-stack.md)
- [Traefik Compose stack](traefik-compose-stack.md)
