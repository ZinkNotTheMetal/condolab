# SearXNG Compose stack

This is the private metasearch step for Condolab.

## Goal

Stand up one privacy-friendly search service behind Traefik so trusted lab
clients can use a cleaner search experience now and future AI workloads can use
one local search backend later.

## Stack location

- `src/apps/searxng/`

## Included behavior

- runs SearXNG behind Traefik as `https://search.zinkzone.tech`
- uses Valkey for cache support and future limiter support
- stores SearXNG cache under `/condolab-data-zfs/apps/searxng/cache`
- stores Valkey data under `/condolab-data-zfs/apps/searxng/valkey`
- joins the shared `proxy` network for Traefik routing

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Configuration notes

- `SEARXNG_BASE_URL` in `compose.yaml` is the final routed hostname
- `SEARXNG_SECRET` comes from Infisical. Generate it with `openssl rand -hex 32`
- keep `server.limiter` off while the service remains private-only
- turn `server.limiter` on before exposing the service outside trusted clients

## Why this one is useful

- it simplifies day-to-day search by removing some ads and result clutter
- it creates one reusable backend for AI tools that need web search
- it keeps your search entrypoint under your control instead of tying that habit
  to one commercial search profile

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Ollama Compose stack](ollama-compose-stack.md)
- [KaraKeep Compose stack](karakeep-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
