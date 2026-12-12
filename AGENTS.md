# Homelab repo: rules for agents

Docker Compose stacks for a NixOS homelab host, one per service in `services/<name>/`.
Services are reached over Tailscale Services; Caddy serves them at `<name>.grieco.tech`.

## Data layout (required for every service)

Every bind-mounted host path in a compose file must live under one of these:

| Folder | Put here | Backed up? | In git? |
| --- | --- | --- | --- |
| `./db/` | Live database files (Postgres/MySQL data dirs, Vault raft, actively-written SQLite) | No | No |
| `./cache/` | Anything regenerable: model caches, downloads, temp, build output | No | No |
| `./data/` | Everything else worth keeping: app state, certs, uploads not on the NAS, dumps | Yes | No |

- Never mount host paths outside these three (except read-only config files tracked in git, e.g. `./vault.hcl:ro`).
- Anything in `./db/` MUST have a consistent copy in `./data/`: either the app's built-in export/dump
  feature, or a dump written to `./data/dumps/` (Backrest runs pre-backup hooks). Tell the user which.
- Low-value SQLite (e.g. notification caches) can go in `./cache/`. Valuable SQLite goes in `./db/` plus an export.
- Large media belongs on the TrueNAS NFS mounts (e.g. `/mnt/immich`), not under `services/`.

Backups (Backrest/restic) cover `services/` and exclude `**/db`, `**/cache`, `**/.terraform`, `**/node_modules`.
Following the layout means no backup config changes are needed.

## Secrets

- Secrets go in `services/<name>/.env` only. Never in `compose.yaml`, never committed.
- Always add or update `services/<name>/.env.example` with every key and empty values.
- Use `${VAR:?Set VAR in .env}` for required secrets so compose fails loudly if missing.
- Never print secret values in output or commit messages.

## Compose conventions

- `container_name: app-<service>` (`app-<service>-<component>` for multi-container stacks).
- Publish ports on `127.0.0.1` only (`127.0.0.1:PORT:PORT`). Docker published ports bypass the host firewall.
- `restart: always` (or `unless-stopped`).
- No Tailscale sidecar containers. Exposure is via Tailscale Services on the host.
- Pin database images by tag (and digest where upstream does).

## Exposing a new service (tell the user to do these; don't run them)

1. Terraform: add `"<name>"` to `locals.services` in `terraform/main.tf` (creates `svc:<name>`).
2. Host: `sudo tailscale serve --service=svc:<name> --tls-terminated-tcp=443 tcp://127.0.0.1:<port>`
   (plain `--tcp` only if the app terminates its own TLS).
3. Caddy needs no change; `https://<name>.grieco.tech` works automatically.

## Never

- Never run `docker compose down -v` or delete anything under `db/` or `data/`.
- Never commit anything under `db/`, `cache/`, `data/`, or any `.env` file. Check `git status` before committing.
- Never open ports on the router or suggest port-forwarding.
