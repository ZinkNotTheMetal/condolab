# The name in the address of the sign-in page, zinkzone.cloudflareaccess.com. It is set in
# the dashboard, and has to match. Changing it can break the passkeys.
locals {
  cloudflare_account_name = "zinkzone"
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
