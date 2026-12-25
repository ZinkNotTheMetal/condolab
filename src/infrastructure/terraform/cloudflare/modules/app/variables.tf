variable "account_id" {
  type = string
}

variable "zone_id" {
  type = string
}

variable "key" {
  description = "Name of the app in Cloudflare, the same as its folder in src/apps."
  type        = string
}

variable "name" {
  description = "Name on the sign-in page."
  type        = string
}

variable "hostname" {
  type = string
}

variable "service" {
  description = "Address of the app, as cloudflared reaches it."
  type        = string
}

variable "public" {
  description = "Add the route and the DNS record."
  type        = bool
}

variable "service_tokens" {
  description = "One service token for each name, for clients that cannot show the sign-in."
  type        = set(string)
}

variable "cloudflare_account_name" {
  description = "Name of the Cloudflare Zero Trust account, from the address of the sign-in page. It does not decide who can sign in. When set, cloudflared refuses requests that did not pass the sign-in."
  type        = string
  default     = null
}

variable "allowed_emails" {
  type      = string
  sensitive = true
}

variable "allowed_idps" {
  type = list(string)
}
