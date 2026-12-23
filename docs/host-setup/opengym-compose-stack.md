# openGym Compose stack

Workout tracker at `https://gym.zinkzone.tech`, with apps for iPhone, Apple Watch
and Garmin watches.

## Stack location

- `src/apps/opengym/`

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## First sign-in

1. Open `https://gym.zinkzone.tech` and create a profile with a passkey. The
   first profile becomes the admin, so do this right after the first deployment.
2. Under **Settings > Account > Passkeys**, add a second passkey, unless the first
   one is saved in a password manager. Password sign-in is off.

openGym creates its own session key in its data folder.

Passkeys only work on this hostname. Changing it means signing up again. There is
no direct IP address for the same reason.

## Phone and watch

The phone must reach the home network to pair and to sync. Away from home it keeps
working, and syncs the next time the VPN is connected.

1. In the browser, open **Settings > Account > Pair the mobile app**.
2. Enter the code in the phone app.
3. For a Garmin watch, open **Settings > Watches > Garmin** in the phone app.

Garmin support is new. Log a short workout first to check that it syncs.

## AI Coach

The Coach uses Anthropic. Its API key is `ANTHROPIC_APIKEY_OPENGYM` in Infisical.
openGym only accepts keys in its admin page, so `coach-key.mjs` saves the key at
every start. On a new installation, restart `opengym-api` once, because the key can
only be saved after the first start.

A Claude Max plan includes monthly API credit, once a Console organization is linked
under **Settings > Billing** on claude.ai. Do not use the CLI token option in the
app. It is against Anthropic's terms.

To change the provider or model, open **Settings > Account > Admin dashboard > AI
Coach**. The choice is kept after a restart.

- **Ollama:** choose the OpenAI-compatible endpoint, enter
  `http://ollama-app:11434` and leave the key empty.

No local model was good enough when tested in December 2026 with a three day plan:

| Model | Result |
| --- | --- |
| `qwen3.6:35b-a3b` | Empty answer, because it thinks first |
| `ministral-3:8b` | Got stuck repeating itself |
| `granite4:32b-a9b-h` | A plan in 4 minutes, with explanations that did not match the exercises |
| `gemma4:26b-a4b` | No answer after 15 minutes |

openGym checks the format of a plan, not whether it makes sense. Read a plan
before you apply it.

## Connectors

`opengym-mcp` lets an AI assistant read and log workouts at
`https://gym.zinkzone.tech/mcp`. Create a token under **Settings > Integrations >
API tokens**. For Claude Code:

```bash
claude mcp add --transport http opengym https://gym.zinkzone.tech/mcp \
  --header "Authorization: Bearer <token>"
```

This only works on the home network or the VPN. Claude and ChatGPT on the web or
phone cannot connect, because they need an address on the public internet.

## Data

Everything is in `/condolab-data-zfs/apps/opengym/data`: profiles, passkeys,
workouts, uploads and the session key.

## Podman

- the web container is not root, so it listens on port `8080` instead of `80`
- `RESOLVER` is the DNS address of the `proxy` network. Update it if
  `podman_proxy_subnet` changes

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Container updates](container-updates.md)
