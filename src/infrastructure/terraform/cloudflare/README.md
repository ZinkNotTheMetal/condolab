# Cloudflare

Terraform for the Cloudflare Tunnels, the Cloudflare Access sign-in, and the DNS records
of [Trek](../../../../docs/host-setup/trek-compose-stack.md) and
[openGym](../../../../docs/host-setup/opengym-compose-stack.md).

## Secrets

These are in the `apps` project in Infisical, under Production. `run.sh` maps them:

| Infisical | Terraform variable |
| --- | --- |
| `CF_HOMELAB_TUNNEL_API_TOKEN` | `cloudflare_api_token` |
| `CF_ACCOUNT_ID` | `cloudflare_account_id` |
| `CF_ZINKZONE_ZONE_ID` | `cloudflare_zone_id` |
| `TREK_ALLOWED_EMAIL` | `allowed_emails["trek"]` |
| `OPENGYM_ALLOWED_EMAIL` | `allowed_emails["opengym"]` |

The last two can have several addresses, separated by commas.

The API token needs Edit for Cloudflare Tunnel, Access: Apps and Policies, Access:
Identity Providers, and Access: Service Tokens on the account, and for DNS on
`zinkzone.tech` only.

## Usage

Once per Mac, at home or on the VPN:

```bash
brew install infisical
infisical login --domain=https://secrets.zinkzone.tech
```

Then, from the repository root:

```bash
just cloudflare plan
just cloudflare apply
```

## Apps

`apps.tf` lists every app with a tunnel. `modules/app` creates the same set for each one:
the tunnel, the sign-in, the route, and the DNS record.

- `public` publishes the app. Keep it `false` until the app itself is secured.
- `service_tokens` has one name per token, for clients that cannot show the Cloudflare
  sign-in, such as the openGym phone app. Use `[]` if there are none.

To add an app:

1. Add `<APP>_ALLOWED_EMAIL` to Infisical, and a line for it in `run.sh`.
2. Add the app to `apps.tf` with `public = false`, and run `just cloudflare apply`.
3. Save `CF_TUNNEL_TOKEN_<APP>` from the output in Infisical, and add `cloudflared` to the
   app's Compose file.
4. Secure the app, set `public` to `true`, and apply again.

## Import

If One-time PIN or Passkeys is already set up in Cloudflare, import it before the first apply, for example:

```bash
just cloudflare import cloudflare_zero_trust_access_identity_provider.one_time_pin accounts/<account ID>/<identity provider ID>
```

## State

`terraform.tfstate` stays in this folder on the Mac and is ignored by Git. It has the
tunnel tokens, the service tokens, and the allowed email addresses in plain text, so do
not share it. The output of `apply` shows the tunnel tokens too. If a token is ever published or shown to anyone
else, it is compromised. Replace it in Cloudflare and Infisical right away.

If the file is lost, everything keeps running, but the resources have to be imported
before the next change.
