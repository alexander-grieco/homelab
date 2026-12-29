locals {
  photos_host = "photos.grieco.me"
}

data "cloudflare_zone" "public" {
  filter = { name = "grieco.me" }
}

# Tunnel
resource "cloudflare_zero_trust_tunnel_cloudflared" "homelab" {
  account_id = var.cloudflare_account_id
  name       = "homelab"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "homelab" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
  config = {
    ingress = [
      { hostname = local.photos_host, service = "http://immich-public-proxy:3000" },
      { service = "http_status:404" },
    ]
  }
}

resource "cloudflare_dns_record" "photos" {
  zone_id = data.cloudflare_zone.public.zone_id
  name    = "photos"
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.homelab.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

data "cloudflare_zero_trust_tunnel_cloudflared_token" "homelab" {
  account_id = var.cloudflare_account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.homelab.id
}

# Access: invite-only login
resource "cloudflare_zero_trust_access_identity_provider" "otp" {
  account_id = var.cloudflare_account_id
  name       = "Email one-time code"
  type       = "onetimepin"
  config     = {}
}

resource "cloudflare_zero_trust_access_policy" "photo_viewers" {
  account_id = var.cloudflare_account_id
  name       = "Photo viewers"
  decision   = "allow"
  include    = [for e in var.photo_viewers : { email = { email = e } }]
}

resource "cloudflare_zero_trust_access_application" "photos" {
  account_id                = var.cloudflare_account_id
  name                      = "Marlowe Photos"
  type                      = "self_hosted"
  domain                    = local.photos_host
  destinations              = [{ type = "public", uri = local.photos_host }]
  session_duration          = "720h" # re-login monthly (30 days)
  allowed_idps              = [cloudflare_zero_trust_access_identity_provider.otp.id]
  auto_redirect_to_identity = true
  policies = [{
    id         = cloudflare_zero_trust_access_policy.photo_viewers.id
    precedence = 1
  }]
}

# Don't keep photos in Cloudflare's cache
resource "cloudflare_ruleset" "photos_no_cache" {
  zone_id = data.cloudflare_zone.public.zone_id
  name    = "No cache for shared photos"
  kind    = "zone"
  phase   = "http_request_cache_settings"
  rules = [{
    description       = "Bypass cache for ${local.photos_host}"
    expression        = "(http.host eq \"${local.photos_host}\")"
    action            = "set_cache_settings"
    action_parameters = { cache = false }
  }]
}
