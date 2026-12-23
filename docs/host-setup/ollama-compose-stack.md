# Ollama Compose stack

Local AI models on the MS-01, using the Intel iGPU through Vulkan.

## Stack location

- `src/apps/ollama/`

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Access pattern

- `https://ollama.zinkzone.tech` through Traefik
- `http://192.168.200.19:11434` directly
- `http://ollama-app:11434` from other apps on the `proxy` network, such as n8n

Ollama has no login. Anyone who can reach these addresses can use it and delete
models.

## Models

Models are stored in `/condolab-data-zfs/apps/ollama/models`.

```bash
docker exec ollama-app ollama list
docker exec ollama-app ollama pull <model>
docker exec ollama-app ollama ps
```

`ollama ps` shows whether a loaded model runs on the GPU or the CPU.

## Related docs

- [Monitoring Compose stack](monitoring-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
