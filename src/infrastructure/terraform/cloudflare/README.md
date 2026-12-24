# Cloudflare

Terraform for the Cloudflare Tunnel, the Cloudflare Access sign-in, and the DNS record
of [Trek](../../../../docs/host-setup/trek-compose-stack.md).

## Secrets

These are in the `apps` project in Infisical, under Production. `run.sh` maps them:

| Infisical | Terraform variable |
| --- | --- |
| `CF_HOMELAB_TUNNEL_API_TOKEN` | `cloudflare_api_token` |
| `CF_ACCOUNT_ID` | `cloudflare_account_id` |
| `CF_ZINKZONE_ZONE_ID` | `cloudflare_zone_id` |
| `TREK_ALLOWED_EMAIL` | `trek_allowed_emails` |

`TREK_ALLOWED_EMAIL` can have several addresses, separated by commas.

The API token needs Edit for Cloudflare Tunnel, Access: Apps and Policies, and Access:
Identity Providers on the account, and for DNS on `zinkzone.tech` only.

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

`trek_public` in `variables.tf` publishes Trek. On a new Trek installation, set it to
`false` until sign-ups are off in Trek.

If One-time PIN or Passkeys is already set up in Cloudflare, import it before the first apply, for example:

```bash
just cloudflare import cloudflare_zero_trust_access_identity_provider.one_time_pin accounts/<account ID>/<identity provider ID>
```

## State

`terraform.tfstate` stays in this folder on the Mac and is ignored by Git. It has the
tunnel token and the allowed email addresses in plain text, so do not share it. The
output of `apply` shows the token too. If the token is ever published or shown to anyone
else, it is compromised. Replace it in Cloudflare and Infisical right away.

If the file is lost, everything keeps running, but the resources have to be imported
before the next change.
