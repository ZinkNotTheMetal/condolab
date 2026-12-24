variable "trek_public" {
  description = "Publish Trek outside the VPN. Turn off sign-ups in Trek first."
  type        = bool
  default     = true
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "cloudflare_account_id" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}

variable "trek_allowed_emails" {
  description = "Addresses that can pass the Cloudflare sign-in, separated by commas."
  type        = string
  sensitive   = true

  validation {
    condition     = alltrue([for email in split(",", var.trek_allowed_emails) : can(regex("^[^@\\s]+@[^@\\s]+$", trimspace(email)))])
    error_message = "Set one or more email addresses, separated by commas."
  }
}
