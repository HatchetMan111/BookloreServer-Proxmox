# BookLore (Proxmox VE Helper-Script)

Install script for [BookLore](https://github.com/booklore-app/booklore) in the
[community-scripts](https://github.com/community-scripts/ProxmoxVE) style.

BookLore is a self-hosted, multi-user digital library with smart shelves, automatic
metadata, Kobo & KOReader sync, BookDrop imports, OPDS support and a built-in reader
for EPUB, PDF and comics.

## Install

```bash
COMMUNITY_SCRIPTS_URL=https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main \
bash -c "$(curl -fsSL https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main/ct/booklore.sh)"
```

`COMMUNITY_SCRIPTS_URL` is required: the engine fetches `install/<app>-install.sh`
from that base, and the default base (community-scripts) no longer ships BookLore.
Without it the run stops with “This script is no longer available”.

The script creates an unprivileged Debian 13 LXC with Docker (nesting + keyctl are
enabled automatically), writes `/opt/booklore/docker-compose.yml` and starts two
containers: `booklore` and `mariadb`.

## Access

`http://<container-ip>:6060` — create the admin account on first start.

## Configuration

| Path in container | Purpose |
| --- | --- |
| `/opt/booklore/data` | App data, metadata, cache (→ `/app/data`) |
| `/opt/booklore/books` | Primary library (→ `/books`) |
| `/opt/booklore/bookdrop` | Drop files here for automatic import (→ `/bookdrop`) |
| `/opt/booklore/config` | MariaDB data (→ `/config`) |
| `/opt/booklore/.env` | Generated DB passwords, port, timezone |

Change the port with `BOOKLORE_PORT` in `/opt/booklore/.env`, then
`docker compose -f /opt/booklore/docker-compose.yml up -d`.

## Update

```bash
COMMUNITY_SCRIPTS_URL=https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main \
bash -c "$(curl -fsSL https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main/ct/booklore.sh)" --update
```

or manually:

```bash
docker compose -f /opt/booklore/docker-compose.yml pull
docker compose -f /opt/booklore/docker-compose.yml up -d
```

## Notes

- BookLore's file operations are built for **local** file systems. If the library
  lives on NFS/SMB, set `DISK_TYPE=NETWORK` in the compose file.
- Resources: 3 cores / 4 GB RAM / 10 GB disk are the defaults; the first start
  downloads the images (~1 GB).
- The script was removed from community-scripts in March 2026 because the upstream
  repository had moved; this version targets the current `booklore-app/booklore` image.