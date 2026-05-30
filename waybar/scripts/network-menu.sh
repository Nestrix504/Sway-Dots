#!/bin/bash

set -e

notify() { echo "[*] $1"; }

connmanctl scan wifi > /dev/null 2>&1
sleep 1

SERVICES=$(connmanctl services 2>/dev/null | grep 'wifi_')
if [ -z "$SERVICES" ]; then
    notify "No se encontraron redes Wi-Fi."
    exit 1
fi

LIST=""
while IFS= read -r line; do
    clean=$(echo "$line" | sed 's/^...//')
    svc=$(echo "$clean" | grep -o 'wifi_[^ ]*')
    [ -z "$svc" ] && continue
    name=$(echo "$clean" | sed "s/[[:space:]]*${svc}.*$//" | sed 's/[[:space:]]*$//')
    sec="OPEN"
    echo "$svc" | grep -q '_psk$' && sec="SECURED"
    st=""
    echo "$line" | grep -q '^\*' && st="CONECTADO"
    LIST="${LIST}${name}|${sec}|${st}|${svc}"$'\n'
done <<< "$SERVICES"
LIST=${LIST%$'\n'}

CHOICE=$(echo "$LIST" | column -t -s '|' -o '  ' | fzf --prompt="Red WiFi > " --height=20)

[ -z "$CHOICE" ] && notify "Cancelado." && exit 0

SERVICE=$(echo "$CHOICE" | grep -o 'wifi_[^ ]*')
NAME=$(echo "$CHOICE" | sed "s/[[:space:]]*${SERVICE}$//" | sed 's/[[:space:]]*\[SECURED\]//;s/[[:space:]]*\[OPEN\]//;s/[[:space:]]*CONECTADO//' | xargs)

if echo "$CHOICE" | grep -q 'CONECTADO'; then
    notify "Ya conectado a: $NAME"
    exit 0
fi

if echo "$SERVICE" | grep -q '_psk$'; then
    read -rsp "Contrasena para $NAME: " PASSWORD
    echo
    [ -z "$PASSWORD" ] && notify "Contrasena requerida." && exit 1
    OUTPUT=$(printf 'agent on\nconnect %s\n%s\nquit\n' "$SERVICE" "$PASSWORD" | connmanctl 2>&1)
else
    OUTPUT=$(printf 'connect %s\nquit\n' "$SERVICE" | connmanctl 2>&1)
fi

if echo "$OUTPUT" | grep -qi "Connected"; then
    notify "Conectado a $NAME"
else
    notify "Error al conectar a $NAME (verifica contrasena)"
    exit 1
fi
