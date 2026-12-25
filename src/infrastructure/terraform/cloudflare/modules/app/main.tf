resource "cloudflare_zero_trust_tunnel_cloudflared" "this" {
  account_id = var.account_id
  name       = var.key
  config_src = "cloudflare"
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "this" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

resource "cloudflare_zero_trust_access_policy" "people" {
  account_id = var.account_id
  name       = var.key
  decision   = "allow"
  include    = [for email in split(",", var.allowed_emails) : { email = { email = trimspace(email) } }]
}

resource "cloudflare_zero_trust_access_service_token" "this" {
  for_each = var.service_tokens

  account_id = var.account_id
  name       = "${var.key}-${each.key}"
  duration   = "8760h"

  # Takes a removed token out of the policy before it is deleted.
  lifecycle {
    create_before_destroy = true
  }
}

# "non_identity" is Service Auth in the dashboard.
resource "cloudflare_zero_trust_access_policy" "service_tokens" {
  count = length(var.service_tokens) > 0 ? 1 : 0

  account_id = var.account_id
  name       = "${var.key}-service-tokens"
  decision   = "non_identity"
  include    = [for token in cloudflare_zero_trust_access_service_token.this : { service_token = { token_id = token.id } }]

  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_zero_trust_access_application" "this" {
  account_id       = var.account_id
  name             = var.name
  type             = "self_hosted"
  domain           = var.hostname
  session_duration = "720h"
  allowed_idps     = var.allowed_idps

  policies = [
    for index, id in concat(cloudflare_zero_trust_access_policy.service_tokens[*].id, [cloudflare_zero_trust_access_policy.people.id]) :
    { id = id, precedence = index + 1 }
  ]

  # Phone apps ask with OPTIONS first, and cannot send their service token with that.
  options_preflight_bypass = length(var.service_tokens) > 0 ? true : null
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "this" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id

  config = {
    ingress = concat(
      var.public ? [{
        hostname = var.hostname
        service  = var.service
        origin_request = var.cloudflare_account_name == null ? null : {
          access = {
            required  = true
            team_name = var.cloudflare_account_name
            aud_tag   = [cloudflare_zero_trust_access_application.this.aud]
          }
        }
      }] : [],
      [{ service = "http_status:404" }],
    )
  }

  # The sign-in must exist before the app is public.
  depends_on = [cloudflare_zero_trust_access_application.this]
}

resource "cloudflare_dns_record" "this" {
  count = var.public ? 1 : 0

  zone_id = var.zone_id
  name    = var.hostname
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.this.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1

  depends_on = [cloudflare_zero_trust_tunnel_cloudflared_config.this]
}
