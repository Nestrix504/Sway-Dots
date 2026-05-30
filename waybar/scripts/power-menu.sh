#!/bin/bash
options="Apagar\nReiniciar\nSuspender\nCerrar sesión"
selected=$(echo -e "$options" | rofi -dmenu -p "Acción de energía:")

case $selected in
    Apagar)
        sudo poweroff
        ;;
    Reiniciar)
        sudo reboot
        ;;
    Suspender)
        sudo zzz
        ;;
    "Cerrar sesión")
        swaymsg exit
        ;;
esac

