#!/usr/bin/env bash
# Maps the names in Infisical to the Terraform variables.
set -euo pipefail

export TF_VAR_cloudflare_api_token="${CF_HOMELAB_TUNNEL_API_TOKEN:?missing in Infisical}"
export TF_VAR_cloudflare_account_id="${CF_ACCOUNT_ID:?missing in Infisical}"
export TF_VAR_cloudflare_zone_id="${CF_ZINKZONE_ZONE_ID:?missing in Infisical}"

# One line per app in apps.tf.
export TF_VAR_allowed_emails="{
  trek    = \"${TREK_ALLOWED_EMAIL:?missing in Infisical}\"
  opengym = \"${OPENGYM_ALLOWED_EMAIL:?missing in Infisical}\"
}"

# Only when needed, because it downloads from the Terraform registry.
terraform validate >/dev/null 2>&1 || terraform init -input=false >/dev/null
terraform "$@"
