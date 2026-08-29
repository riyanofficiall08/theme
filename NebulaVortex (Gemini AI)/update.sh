#!/usr/bin/env bash

set -e

REPO_RAW_URL="https://raw.githubusercontent.com/USERNAME/nebulavortex-pterodactyl/main"
PANEL_DIR="/var/www/pterodactyl"

echo "=== Memperbarui Theme NebulaVortex UI ==="

if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Jalankan script ini sebagai root!"
    exit 1
fi

cd "$PANEL_DIR"

echo "[+] Mengunduh versi terbaru..."
curl -fsSL "$REPO_RAW_URL/resources/scripts/styles/nebulavortex.css" -o resources/scripts/styles/nebulavortex.css
curl -fsSL "$REPO_RAW_URL/resources/scripts/CustomThemeApp.tsx" -o resources/scripts/CustomThemeApp.tsx

echo "[+] Membangun ulang produksi..."
yarn build:production || npm run build:production
php artisan view:clear
php artisan config:clear

chown -R www-data:www-data "$PANEL_DIR/resources" "$PANEL_DIR/public"
echo "[SUCCESS] Update NebulaVortex UI selesai!"
