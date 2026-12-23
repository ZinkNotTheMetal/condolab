# Plex Docker Compose stack

Plex media server stack for the condo lab.

## Includes

- Plex Media Server
- NAS-backed movie and TV libraries
- local transcode path on the host
- Traefik labels for the `plex.zinkzone.tech` endpoint

## Why

This stack keeps the large media libraries on the NAS while using the Docker
host only for Plex configuration and temporary transcode files.

## Files

- `compose.yaml`
- `.doco-cd.yml`

## Usage

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../README.md).

## Media paths

- movies: `/mnt/Media/Movies`
- TV shows: `/mnt/Media/TV Shows`

## Notes

- the NAS media mounts come from the Ansible-managed `/mnt/Media` mount
- transcode files can remain local to the machine because they are temporary and
  should not be replicated with the media library
- Plex can use the Intel iGPU through `/dev/dri`, but hardware transcoding still
  needs to be enabled in the Plex server settings after first login
- the stack publishes port `32400` directly for Plex-native clients while also
  exposing Plex through Traefik at `https://plex.zinkzone.tech`
- centralized logs will flow into Loki automatically through the host collector
