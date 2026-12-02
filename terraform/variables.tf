variable "cloudflare_account_id" {
  type        = string
  description = "The account id of the cloudflare account to create cloudflare specific resrouces"
}

variable "photo_viewers" {
  type        = list(string)
  description = "Emails allowed through Cloudflare Access to the shared-photos site"
}

