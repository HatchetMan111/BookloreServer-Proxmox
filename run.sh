#!/usr/bin/env bash
# Ein-Zeilen-Installer für BookLore (community-scripts-Stil).
# Aufruf:  bash -c "$(curl -fsSL https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main/run.sh)"
set -euo pipefail
REPO="https://raw.githubusercontent.com/HatchetMan111/BookloreServer-Proxmox/main"
export COMMUNITY_SCRIPTS_URL="$REPO"
exec bash -c "$(curl -fsSL "$REPO/ct/booklore.sh")"