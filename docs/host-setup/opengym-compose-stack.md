# openGym Compose stack

Workout tracker at `https://gym.zinkzone.tech`, with apps for iPhone, Apple Watch
and Garmin watches. At home and on the VPN that address goes to Traefik. Everywhere else
it goes through a Cloudflare Tunnel, so no router port is open.

## Stack location

- `src/apps/opengym/`

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Secrets

They are in the `apps` project in Infisical, under Production:

- `ANTHROPIC_APIKEY_OPENGYM` is for the [AI Coach](#ai-coach).
- `CF_TUNNEL_TOKEN_OPENGYM` connects the tunnel. Anyone with it can run the tunnel, so
  treat it like a password.

## First sign-in

On a new installation, set `INVITE_ONLY` to `"0"` in `compose.yaml` until the first
profile exists. Nobody can create an invite code before that.

1. Open `https://gym.zinkzone.tech` and create a profile with a passkey. The
   first profile becomes the admin, so do this right after the first deployment.
2. Under **Settings > Account > Passkeys**, add a second passkey, unless the first
   one is saved in a password manager. Password sign-in is off.

Anyone else needs an invite code, from **Settings > Account > Admin dashboard**. Using
openGym without an account is off.

openGym creates its own session key in its data folder.

Passkeys only work on this hostname. Changing it means signing up again. There is
no direct IP address for the same reason.

## Access from outside

[Terraform](../../src/infrastructure/terraform/cloudflare/README.md) manages the tunnel,
the Cloudflare sign-in, the service tokens, and the DNS record. On a new installation, do
these in order, so openGym is never public without protection:

1. With `public` set to `false` for openGym in `apps.tf`, run `just cloudflare apply`.
   It creates the tunnel and the sign-in, but no route.
2. The end of the output shows `CF_TUNNEL_TOKEN_OPENGYM` with its value. Save it in
   Infisical, then deploy openGym. `just cloudflare output` shows it again.
3. Check that openGym refuses a new profile without an invite code.
4. Set `public` to `true` and run `just cloudflare apply` again.

| Client | At Cloudflare | In openGym |
| --- | --- | --- |
| Browser | Passkey or emailed code, for the addresses in `OPENGYM_ALLOWED_EMAIL` | Passkey |
| Phone app | Service token | Pairing code |
| Watch | Nothing, it syncs through the phone | Nothing |

Cloudflare asks a browser again after 30 days. `OPTIONS` requests pass without a
sign-in, because the phone app cannot connect without them. They return no data.

Check it with Wi-Fi and the VPN off. Cloudflare must ask for a sign-in before openGym
appears. At home, Pi-hole must only answer with Traefik. The second command prints
nothing:

```bash
dig +short @192.168.0.111 gym.zinkzone.tech         # 192.168.200.200
dig +short @192.168.0.111 gym.zinkzone.tech AAAA
```

To stop outside access, set `public` to `false` and apply. openGym keeps working
at home and on the VPN.

### Service tokens

Each name in `service_tokens` for openGym in `apps.tf` is the token of one phone. To add
or remove a phone, change the list and apply. The other phones keep working.

This shows the Client ID and Client Secret of every phone:

```bash
just cloudflare output service_tokens
```

#### When a token expires

A token lasts one year. After that, the phone cannot sync outside the VPN. It keeps new
workouts and syncs them at home or on the VPN. Browsers are not affected.

[n8n](n8n-compose-stack.md#workflows) creates a Todoist task 30 days before a token expires.
As a backup, Cloudflare can send an email a week before: open **Notifications**, select
**Add**, and choose **Expiring Access Service Token**.

To renew a token before it expires:

1. In Cloudflare, open **Zero Trust > Access controls > Service credentials > Service
   Tokens**. The list has a token for each phone, such as `opengym-william-phone`.
2. Select the refresh action of the token. It is valid for one year from that day.

Nothing changes on the phone, in Terraform, or in Infisical.

If it has already expired, try the same steps first. If the phone still does not sync,
or the secret was lost or shown to someone else, replace the token:

1. In `apps.tf`, change its name in `service_tokens`, for example from `william-phone` to
   `william-phone-2`, and run `just cloudflare apply`. The old token stops working.
2. Run `just cloudflare output service_tokens` to see the new values.
3. On the phone, enter them under **Settings > Server & sync > Cloudflare Access**.

## Phone and watch

1. On the first screen of the phone app, open **Connection settings**. Enter
   `https://gym.zinkzone.tech` and the phone's [service token](#service-tokens). On a
   phone that is already paired, use **Settings > Server & sync > Cloudflare Access**.
2. In the browser, open **Settings > Account > Pair the mobile app**.
3. Enter the code in the phone app.
4. For a Garmin watch, open **Settings > Watches > Garmin** in the phone app.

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

Ollama does not work, because the firewall for [public apps](traefik-compose-stack.md#public-apps)
blocks it. To use it, add an exception for its address there first.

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
phone cannot connect, because they cannot pass the Cloudflare sign-in.

## Data

Everything is in `/condolab-data-zfs/apps/opengym/data`: profiles, passkeys,
workouts, uploads and the session key.

## Podman

- the web container is not root, so it listens on port `8080` instead of `80`
- `RESOLVER` is the DNS address of the `opengym` network. Update it if the network changes
  in `podman_public_networks`
- the containers are read-only. Only the data folder is kept, and the rest is in memory
- `CF_CONNECTING_IP` limits failed sign-ins per visitor behind the tunnel. Traefik
  removes that header, so a device at home cannot fake its address. Everyone who comes
  through Traefik shares one limit

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Container updates](container-updates.md)
