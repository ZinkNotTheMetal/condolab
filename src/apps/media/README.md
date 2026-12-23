# Media Docker Compose stack

Media automation stack for the condo lab.

## Includes

- Sonarr for TV automation
- Radarr for movie automation
- Prowlarr for indexer management
- FlareSolverr for compatible indexer access
- Seerr for media requests
- Traefik labels for the user-facing web apps

## Why

This stack keeps the day-to-day media workflow together so downloads, indexers,
library automation, and requests can share one set of paths and one deployment
boundary.

## Files

- `compose.yaml`
- `.doco-cd.yml`

## Usage

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../README.md).

## Media paths

- downloads: `/mnt/Files/Torrent-Data`
- movies: `/mnt/Media/Movies`
- TV shows: `/mnt/Media/TV Shows`

## Service URLs

- `https://sonarr.zinkzone.tech`
- `https://radarr.zinkzone.tech`
- `https://prowlarr.zinkzone.tech`
- `https://seerr.zinkzone.tech`

## Notes

- qBittorrent is in its own stack, [qbittorrent](../qbittorrent/README.md)
- keep `/mnt/Files/Torrent-Data` mounted as `/downloads` in qBittorrent, Sonarr,
  and Radarr, so finished files can be imported without path mapping
