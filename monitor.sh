#!/usr/bin/env bash
# Pintasan agar perintah di modul (~/linuxops15/monitor.sh) tetap berjalan.
# Script utama ada di src/monitor.sh
exec "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/src/monitor.sh" "$@"
