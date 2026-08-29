#!/usr/bin/env bash

set -e

PANEL_DIR="/var/www/pterodactyl"

echo "=== Memulai Uninstall NebulaVortex UI ==="

if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Jalankan script ini sebagai root!"
    exit 1
fi

cd "$PANEL_DIR"

if [ -f resources/scripts/styles/nebulavortex.css ]; then
    rm -f resources/scripts/styles/nebulavortex.css
    rm -f resources/scripts/CustomThemeApp.tsx
    
    sed -i "/nebulavortex.css/d" resources/scripts/index.tsx
    
    echo "[+] Membangun ulang UI standar Pterodactyl..."
    yarn build:production || npm run build:production
    php artisan view:clear
    php artisan config:clear
    
    chown -R www-data:www-data "$PANEL_DIR/resources" "$PANEL_DIR/public"
    echo "[SUCCESS] Theme NebulaVortex berhasil dicopot."
else
    echo "[INFO] Theme NebulaVortex tidak terdeteksi."
fi
