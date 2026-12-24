# Trek was created before the module. These keep Terraform from creating it again, and
# can be deleted after the next apply.
moved {
  from = cloudflare_zero_trust_tunnel_cloudflared.trek
  to   = module.app["trek"].cloudflare_zero_trust_tunnel_cloudflared.this
}

moved {
  from = cloudflare_zero_trust_access_policy.trek
  to   = module.app["trek"].cloudflare_zero_trust_access_policy.people
}

moved {
  from = cloudflare_zero_trust_access_application.trek
  to   = module.app["trek"].cloudflare_zero_trust_access_application.this
}

moved {
  from = cloudflare_zero_trust_tunnel_cloudflared_config.trek
  to   = module.app["trek"].cloudflare_zero_trust_tunnel_cloudflared_config.this
}

moved {
  from = cloudflare_dns_record.trek
  to   = module.app["trek"].cloudflare_dns_record.this
}
