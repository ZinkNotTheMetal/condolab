# Settings for the whole domain. The address of zinkzone.tech itself is not here, because
# UniFi updates it for the VPN.
locals {
  domain = "zinkzone.tech"
}

# This domain sends no email, so receivers should reject any that claims to.
resource "cloudflare_dns_record" "spf" {
  zone_id = var.cloudflare_zone_id
  name    = local.domain
  type    = "TXT"
  content = "\"v=spf1 -all\""
  ttl     = 1
}

resource "cloudflare_dns_record" "dmarc" {
  zone_id = var.cloudflare_zone_id
  name    = "_dmarc.${local.domain}"
  type    = "TXT"
  content = "\"v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s\""
  ttl     = 1
}

# It accepts no email either.
resource "cloudflare_dns_record" "null_mx" {
  zone_id  = var.cloudflare_zone_id
  name     = local.domain
  type     = "MX"
  content  = "."
  priority = 0
  ttl      = 1
}

# Only Let's Encrypt may issue certificates, which Traefik uses. Cloudflare adds the
# issuers of its own certificates, and does not show them in the dashboard.
resource "cloudflare_dns_record" "caa" {
  for_each = toset(["issue", "issuewild"])

  zone_id = var.cloudflare_zone_id
  name    = local.domain
  type    = "CAA"
  ttl     = 1

  data = {
    flags = 0
    tag   = each.key
    value = "letsencrypt.org"
  }
}

# Cloudflare is also the registrar, and adds the DS record within two days.
resource "cloudflare_zone_dnssec" "this" {
  zone_id = var.cloudflare_zone_id
  status  = "active"
}

resource "cloudflare_zone_setting" "min_tls_version" {
  zone_id    = var.cloudflare_zone_id
  setting_id = "min_tls_version"
  value      = "1.2"
}
