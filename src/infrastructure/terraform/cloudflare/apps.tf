# Every app with a Cloudflare Tunnel. Its allowed addresses come from run.sh.
locals {
  apps = {
    trek = {
      name     = "Trek"
      hostname = "trek.zinkzone.tech"
      service  = "http://trek-app:3000"
      # Turn off sign-ups in Trek first.
      public             = true
      service_tokens     = []
      check_access_token = true
    }
    opengym = {
      name     = "openGym"
      hostname = "gym.zinkzone.tech"
      service  = "http://opengym-app:8080"
      # Turn on INVITE_ONLY in openGym first.
      public = true
      # The phone app cannot show the sign-in, so each phone gets a service token.
      service_tokens = ["william-phone"]
      # The phone app also sends requests without a token, which this would refuse.
      check_access_token = false
    }
  }
}

module "app" {
  source   = "./modules/app"
  for_each = local.apps

  account_id     = var.cloudflare_account_id
  zone_id        = var.cloudflare_zone_id
  key            = each.key
  name           = each.value.name
  hostname       = each.value.hostname
  service        = each.value.service
  public         = each.value.public
  service_tokens = each.value.service_tokens
  allowed_emails = var.allowed_emails[each.key]

  cloudflare_account_name = each.value.check_access_token ? local.cloudflare_account_name : null

  # The emailed code sets up a passkey, and is the way in where passkeys do not work.
  allowed_idps = [
    cloudflare_zero_trust_access_identity_provider.passkeys.id,
    cloudflare_zero_trust_access_identity_provider.one_time_pin.id,
  ]
}
