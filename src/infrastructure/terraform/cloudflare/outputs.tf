data "cloudflare_zero_trust_tunnel_cloudflared_token" "trek" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.trek.id
}

# Shown in full on purpose, to copy it to Infisical.
output "ensure_this_is_in_infisical" {
  value = {
    CF_TUNNEL_TOKEN_TREK = nonsensitive(data.cloudflare_zero_trust_tunnel_cloudflared_token.trek.token)
    WARNING              = "This token is sensitive. If it is ever published or shown to anyone else, it is compromised. Replace it in Cloudflare and Infisical right away."
  }
}
