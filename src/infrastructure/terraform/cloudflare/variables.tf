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

variable "allowed_emails" {
  description = "Addresses that can pass the Cloudflare sign-in of each app, separated by commas."
  type        = map(string)
  sensitive   = true

  validation {
    condition     = alltrue([for email in split(",", join(",", values(var.allowed_emails))) : can(regex("^[^@\\s]+@[^@\\s]+$", trimspace(email)))])
    error_message = "Set one or more email addresses for each app, separated by commas."
  }
}
