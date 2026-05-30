#!/bin/bash

# Reinicia Waybar limpiamente
# Como ahora solo hay un estilo fijo (style.css), ya no es necesario
# forzar rutas explicitas — Waybar busca en ~/.config/waybar/ por defecto.

pkill waybar 2>/dev/null
sleep 0.3
waybar > /dev/null 2>&1 &
