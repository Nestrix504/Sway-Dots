#!/bin/bash

# ═══════════════════════════════════════════════════════════════════════════
# install.sh — Instalador de dotfiles
# ═══════════════════════════════════════════════════════════════════════════
# Hace backup de las configs existentes, copia las nuevas y verifica
# dependencias básicas.
#
# Uso: ./install.sh
# ═══════════════════════════════════════════════════════════════════════════

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config/dotfiles.bak.$(date +%Y%m%d-%H%M%S)"

# ─── Colores para mensajes ─────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }

# ─── Directorios a copiar ──────────────────────────────────────────────────
DIRS=("sway" "waybar" "mako" "hypr")

echo ""
echo "  ═══════════════════════════════════════"
echo "   Dotfiles — Instalador"
echo "  ═══════════════════════════════════════"
echo ""

# ─── Verificar que estamos en el directorio correcto ───────────────────────
for d in "${DIRS[@]}"; do
    if [ ! -d "$DOTFILES_DIR/$d" ]; then
        error "No se encuentra el directorio $d/"
        error "Ejecuta el script desde la carpeta de dotfiles."
        exit 1
    fi
done

# ─── Backup de configs existentes ──────────────────────────────────────────
EXISTING=()
for d in "${DIRS[@]}"; do
    [ -d "$CONFIG_DIR/$d" ] && EXISTING+=("$d")
done

if [ ${#EXISTING[@]} -gt 0 ]; then
    echo "  Directorios existentes en ~/.config/:"
    for d in "${EXISTING[@]}"; do
        echo "    - $d"
    done
    echo ""
    echo -n "  Se crear\u00e1 backup en: $BACKUP_DIR"
    echo ""
    read -rp "  Continuar? [s/N] " CONFIRM
    if [[ ! "$CONFIRM" =~ ^[sSyY] ]]; then
        echo "  Cancelado."
        exit 0
    fi

    mkdir -p "$BACKUP_DIR"
    for d in "${EXISTING[@]}"; do
        cp -r "$CONFIG_DIR/$d" "$BACKUP_DIR/"
        info "Backup de $d creado"
    done
fi

# ─── Copiar configs nuevas ─────────────────────────────────────────────────
echo ""
for d in "${DIRS[@]}"; do
    rm -rf "$CONFIG_DIR/$d"
    cp -r "$DOTFILES_DIR/$d" "$CONFIG_DIR/$d"
    info "Configuraci\u00f3n copiada: $d"
done

# ─── Verificar dependencias ────────────────────────────────────────────────
echo ""
echo "  ── Dependencias ──"

DEPS=("waybar" "mako" "fzf" "rofi" "pactl" "connmanctl" "cpupower")
for dep in "${DEPS[@]}"; do
    if command -v "$dep" &>/dev/null; then
        info "$dep encontrado"
    else
        warn "$dep no encontrado (puede que uses otro programa similar)"
    fi
done

# ─── Verificar sudoers para power-profile ──────────────────────────────────
if [ -f /etc/sudoers.d/waybar-power ]; then
    info "Sudoers para power-profile ya configurado"
else
    warn "Sudoers para power-profile no configurado."
    echo "  Para que el perfil de energía funcione, ejecuta como root:"
    echo "    echo '$USER ALL=(ALL) NOPASSWD: /usr/bin/tee' > /etc/sudoers.d/waybar-power"
    echo "    chmod 440 /etc/sudoers.d/waybar-power"
fi

# ─── Verificar servicio cpupower ────────────────────────────────────────────
if rc-service cpupower status &>/dev/null; then
    info "Servicio cpupower activo"
else
    warn "Servicio cpupower no activo. Para habilitarlo:"
    echo "    sudo rc-update add cpupower default"
    echo "    sudo rc-service cpupower start"
fi

# ─── Mensaje final ─────────────────────────────────────────────────────────
echo ""
echo "  ═══════════════════════════════════════"
echo "   Instalaci\u00f3n completada."
echo "  ═══════════════════════════════════════"
echo ""
echo "  Backups en: $BACKUP_DIR"
echo ""
echo "  Para aplicar los cambios:"
echo "    Sway:     reboot o S+Shift+C (reload)"
echo "    Waybar:   pkill waybar && waybar &"
echo "    Hyprland: hyprctl reload config"
echo ""
