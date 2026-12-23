# Maintenance page for photos.grieco.me: if the tunnel or the proxy behind it
# is down, the Worker serves a "back soon" page instead of Cloudflare's error.
# Cloudflare Access still runs before the Worker.

resource "cloudflare_workers_script" "photos_maintenance" {
  account_id         = var.cloudflare_account_id
  script_name        = "photos-maintenance"
  main_module        = "worker.js"
  compatibility_date = "2026-12-01"
  content            = file("${path.module}/config/cloudflare/maintenance.js")
}

resource "cloudflare_workers_route" "photos" {
  zone_id = data.cloudflare_zone.public.zone_id
  pattern = "${local.photos_host}/*"
  script  = cloudflare_workers_script.photos_maintenance.script_name
}
