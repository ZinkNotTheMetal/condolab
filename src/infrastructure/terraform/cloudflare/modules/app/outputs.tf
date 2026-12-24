output "tunnel_token" {
  value     = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token
  sensitive = true
}

output "service_tokens" {
  value = {
    for name, token in cloudflare_zero_trust_access_service_token.this : name => {
      client_id     = token.client_id
      client_secret = token.client_secret
    }
  }
  sensitive = true
}
