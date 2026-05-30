#!/bin/bash

# Ruta a tu directorio de fondos de pantalla
WALLPAPERS_DIR=~/Imágenes/Wallpapers/

# Lista todas las imágenes en el directorio y selecciona una al azar
IMAGE=$(find "$WALLPAPERS_DIR" -type f | shuf -n 1)

# Cambia el fondo de pantalla usando swaybg
swaybg -i "$IMAGE" -m fill

