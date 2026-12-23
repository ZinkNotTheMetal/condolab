# SearXNG Docker Compose stack

Private metasearch stack for the condo lab.

## Includes

- SearXNG web application
- Valkey for cache and limiter support
- Traefik labels for the `search.zinkzone.tech` endpoint

## Why

This stack gives the lab one privacy-friendly search entrypoint that can reduce
ad-heavy search noise, keep search habits out of third-party profiles, and act
as a clean backend for future AI search workflows.

## Files

- `compose.yaml`
- `.doco-cd.yml`
- `settings.yml`

## Usage

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../README.md).

## Service URL

- `https://search.zinkzone.tech`

## Notes

- this stack assumes a private lab-first deployment, so `server.limiter` stays
  off until you expose the service beyond trusted clients
- SearXNG joins the shared `proxy` network for Traefik routing while Valkey
  stays private to the stack
- centralized logs will flow into Loki automatically through the host collector
- `image_proxy` stays on so search result image loads do not hand your client IP
  directly to upstream sites
- the first useful AI follow-on is wiring SearXNG into an answer engine such as
  Open WebUI or Perplexica instead of using it only as a browser homepage
