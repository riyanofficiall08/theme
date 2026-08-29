#!/usr/bin/env bash

set -e

COLOR_RESET="\033[0m"
COLOR_CYAN="\033[36m"
COLOR_GREEN="\033[32m"
COLOR_RED="\033[31m"
COLOR_YELLOW="\033[33m"

PANEL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/var/www/pterodactyl_backup_$(date +%Y%m%d_%H%M%S)"
REPO_RAW_URL="https://raw.githubusercontent.com/riyanofficiall08/theme/main/NebulaVortex%20%28Gemini%20AI%29"
print_logo() {
    echo -e "${COLOR_CYAN}"
    echo "======================================================"
    echo "   NEBULAVORTEX UI - Pterodactyl Theme Installer      "
    echo "======================================================"
    echo -e "${COLOR_RESET}"
}

check_environment() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${COLOR_RED}[ERROR] Jalankan script ini sebagai root!${COLOR_RESET}"
        exit 1
    fi

    if [ ! -d "$PANEL_DIR" ]; then
        echo -e "${COLOR_RED}[ERROR] Pterodactyl Panel tidak ditemukan di $PANEL_DIR!${COLOR_RESET}"
        exit 1
    fi

    echo -e "${COLOR_GREEN}[OK] Pterodactyl terdeteksi.${COLOR_RESET}"
}

check_dependencies() {
    echo -e "${COLOR_YELLOW}[+] Memeriksa dependency...${COLOR_RESET}"
    local deps=("curl" "tar" "node" "npm" "yarn")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            echo -e "${COLOR_RED}[ERROR] $dep tidak ditemukan. Harap install terlebih dahulu.${COLOR_RESET}"
            exit 1
        fi
    done
    echo -e "${COLOR_GREEN}[OK] Semua dependency tersedia.${COLOR_RESET}"
}

create_backup() {
    echo -e "${COLOR_YELLOW}[+] Membuat backup panel ke $BACKUP_DIR...${COLOR_RESET}"
    mkdir -p "$BACKUP_DIR"
    cp -r "$PANEL_DIR/resources" "$BACKUP_DIR/"
    cp -r "$PANEL_DIR/public" "$BACKUP_DIR/"
    echo -e "${COLOR_GREEN}[OK] Backup berhasil dibuat.${COLOR_RESET}"
}

install_theme() {
    echo -e "${COLOR_YELLOW}[+] Mengunduh & memasang file theme NebulaVortex...${COLOR_RESET}"
    cd "$PANEL_DIR"

    mkdir -p resources/scripts/styles

    curl -fsSL "$REPO_RAW_URL/resources/scripts/styles/nebulavortex.css" -o resources/scripts/styles/nebulavortex.css
    curl -fsSL "$REPO_RAW_URL/resources/scripts/CustomThemeApp.tsx" -o resources/scripts/CustomThemeApp.tsx

    if ! grep -q "nebulavortex.css" resources/scripts/index.tsx 2>/dev/null; then
        echo "import './styles/nebulavortex.css';" >> resources/scripts/index.tsx
    fi

    echo -e "${COLOR_YELLOW}[+] Menjalankan proses build assets...${COLOR_RESET}"
    yarn install
    yarn build:production || npm run build:production

    php artisan view:clear
    php artisan config:clear
    
    chown -R www-data:www-data "$PANEL_DIR/resources" "$PANEL_DIR/public"
    echo -e "${COLOR_GREEN}[OK] Theme NebulaVortex berhasil dipasang!${COLOR_RESET}"
}

rollback() {
    echo -e "${COLOR_RED}[!] Instalasi gagal. Mengembalikan backup...${COLOR_RESET}"
    if [ -d "$BACKUP_DIR" ]; then
        cp -rf "$BACKUP_DIR/resources" "$PANEL_DIR/"
        cp -rf "$BACKUP_DIR/public" "$PANEL_DIR/"
        echo -e "${COLOR_YELLOW}[!] Panel dikembalikan ke kondisi semula.${COLOR_RESET}"
    fi
}

trap rollback ERR

print_logo
check_environment
check_dependencies
create_backup
install_theme
