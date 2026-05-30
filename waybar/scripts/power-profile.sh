#!/bin/bash

# ═══════════════════════════════════════════════════════════════════════════
# power-profile.sh — Control de perfiles de energía
# ═══════════════════════════════════════════════════════════════════════════
# Gestiona 3 perfiles combinando el governor de CPU y la preferencia de
# energía (EPP) del driver intel_pstate.
#
# Perfiles:
#   ahorro      → governor=powersave, epp=power
#   balanceado  → governor=powersave, epp=balance_performance
#   rendimiento → governor=performance, epp=performance
#
# Uso:
#   power-profile.sh          → Muestra JSON para Waybar
#   power-profile.sh cycle    → Cambia al siguiente perfil
#   power-profile.sh set <modo> → Fija un perfil específico
# ═══════════════════════════════════════════════════════════════════════════

SYSFS_GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
SYSFS_EPP="/sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference"

# ─── Lee el perfil actual desde sysfs ────────────────────────────────────────
get_profile() {
    local gov epp
    gov=$(cat "$SYSFS_GOV" 2>/dev/null)
    epp=$(cat "$SYSFS_EPP" 2>/dev/null)

    if [ "$gov" = "performance" ]; then
        echo "rendimiento"
    elif [ "$gov" = "powersave" ] && [ "$epp" = "power" ]; then
        echo "ahorro"
    else
        echo "balanceado"
    fi
}

# ─── Escribe governor y EPP en todos los núcleos ────────────────────────────
set_profile() {
    local gov="$1" epp="$2"

    for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        echo "$gov" | sudo tee "$cpu" > /dev/null 2>&1
    done

    for cpu in /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
        echo "$epp" | sudo tee "$cpu" > /dev/null 2>&1
    done
}

# ─── Acciones ────────────────────────────────────────────────────────────────
case "${1:-}" in
    cycle)
        case "$(get_profile)" in
            ahorro)     set_profile "powersave" "balance_performance" ;;
            balanceado) set_profile "performance" "performance" ;;
            rendimiento) set_profile "powersave" "power" ;;
        esac
        ;;
    set)
        case "${2:-}" in
            ahorro|saving|powersave)
                set_profile "powersave" "power" ;;
            balanceado|balanced|ondemand)
                set_profile "powersave" "balance_performance" ;;
            rendimiento|performance)
                set_profile "performance" "performance" ;;
            *)
                echo "Modo invalido: usa ahorro|balanceado|rendimiento"
                exit 1
                ;;
        esac
        ;;
esac

# ─── Salida JSON para Waybar ─────────────────────────────────────────────────
profile=$(get_profile)

case "$profile" in
    ahorro)      icon=" " ;;   # Hoja — ahorro de energía
    balanceado)  icon=" " ;;   # Equilibrio — modo balanceado
    rendimiento) icon=" " ;;   # Rayo — máximo rendimiento
esac

printf '{"text": "%s", "tooltip": "Perfil: %s", "class": "%s"}\n' \
    "$icon" "$profile" "$profile"
