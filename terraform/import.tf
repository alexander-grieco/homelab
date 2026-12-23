# File for importing previously created resources

import {
  for_each = toset(["backrest", "ntfy", "uptime-kuma", "glance"])
  to       = tailscale_service.homelab[each.key]
  id       = "svc:${each.key}"
}
