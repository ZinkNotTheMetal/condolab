# DocuSeal Compose stack

This is the private document signing step for Condolab.

## Goal

Stand up DocuSeal behind Traefik so trusted lab users can upload, fill, and
sign PDF documents without relying on a cloud-only signature platform.

## Stack location

- `src/apps/docuseal/`

## Included behavior

- runs DocuSeal behind Traefik as `https://sign.zinkzone.tech`
- uses the upstream default SQLite-backed setup to keep the private deployment
  small and avoid a separate secrets file
- stores DocuSeal files, SQLite data, and generated runtime secrets under
  `/condolab-data-zfs/apps/docuseal/data`
- joins the shared `proxy` network for Traefik routing

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Operational notes

- DocuSeal upstream supports SQLite by default, and this stack keeps that path
  because it removes the need for a `.env` file in a private single-instance
  deployment
- DocuSeal can generate its own runtime `SECRET_KEY_BASE` inside the mounted
  data directory on first boot, which keeps the initial setup small while still
  persisting the generated secret across restarts
- `FORCE_SSL=true` is set because TLS terminates at Traefik and DocuSeal should
  treat external requests as HTTPS
- `HOST=sign.zinkzone.tech` is set explicitly so DocuSeal uses the routed host
  consistently for link generation and reverse-proxy aware request handling
- the Traefik router also injects explicit `X-Forwarded-Proto` and
  `X-Forwarded-Host` headers so DocuSeal can validate request origin correctly
  and avoid reverse-proxy `422 InvalidAuthenticityToken` failures
- the DocuSeal router uses its own security-headers middleware instead of the
  shared middleware so `Referrer-Policy` stays at `same-origin`, which avoids
  `null` origin failures in the signing flow
- keep this route private or protected at the edge because the first run creates
  the initial admin account in the web UI

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [CloudBeaver Compose stack](cloudbeaver-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
