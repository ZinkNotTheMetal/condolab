locals {
  trek_hostname = "trek.zinkzone.tech"
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "trek" {
  account_id = var.cloudflare_account_id
  name       = "trek"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_access_identity_provider" "one_time_pin" {
  account_id = var.cloudflare_account_id
  name       = "One-time PIN"
  type       = "onetimepin"
  config     = {}
}

resource "cloudflare_zero_trust_access_identity_provider" "passkeys" {
  account_id = var.cloudflare_account_id
  name       = "Passkeys"
  type       = "passkeys"
  config     = { login_page_auto_prompt = true }
}

resource "cloudflare_zero_trust_access_policy" "trek" {
  account_id = var.cloudflare_account_id
  name       = "trek"
  decision   = "allow"
  include    = [for email in split(",", var.trek_allowed_emails) : { email = { email = trimspace(email) } }]
}

resource "cloudflare_zero_trust_access_application" "trek" {
  account_id       = var.cloudflare_account_id
  name             = "Trek"
  type             = "self_hosted"
  domain           = local.trek_hostname
  session_duration = "720h"
  policies         = [{ id = cloudflare_zero_trust_access_policy.trek.id, precedence = 1 }]

  # The emailed code sets up a passkey, and is the way in where passkeys do not work.
  allowed_idps = [
    cloudflare_zero_trust_access_identity_provider.passkeys.id,
    cloudflare_zero_trust_access_identity_provider.one_time_pin.id,
  ]
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "trek" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.trek.id

  config = {
    ingress = concat(
      var.trek_public ? [{ hostname = local.trek_hostname, service = "http://trek-app:3000" }] : [],
      [{ service = "http_status:404" }],
    )
  }

  # The sign-in must exist before Trek is public.
  depends_on = [cloudflare_zero_trust_access_application.trek]
}

resource "cloudflare_dns_record" "trek" {
  count = var.trek_public ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = local.trek_hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.trek.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.trek]
}
