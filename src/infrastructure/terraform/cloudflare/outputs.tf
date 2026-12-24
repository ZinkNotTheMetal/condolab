# Shown in full on purpose, to copy them to Infisical.
output "ensure_this_is_in_infisical" {
  value = merge(
    { for key, app in module.app : "CF_TUNNEL_TOKEN_${upper(key)}" => nonsensitive(app.tunnel_token) },
    { WARNING = "These tokens are sensitive. If one is ever published or shown to anyone else, it is compromised. Replace it in Cloudflare and Infisical right away." },
  )
}

# Hidden after apply. "just cloudflare output service_tokens" shows it.
output "service_tokens" {
  value     = { for key, app in module.app : key => app.service_tokens if length(local.apps[key].service_tokens) > 0 }
  sensitive = true
}
