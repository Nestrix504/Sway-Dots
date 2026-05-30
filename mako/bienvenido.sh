#!/bin/bash

sleep 2

frases=(
  "Hola, listo para el trabajo?"
  "Hay que hacerlo."
  "Ve por ellos tigre."
  "A romperla hoy."
  "Modo chama: ON"
  "Otra vez tu?, ya que."
  "Chambea mas tu procesador que tu."
  )

# Elige una al azar
frase="${frases[RANDOM % ${#frases[@]}]}"

# Manda la noti
notify-send "Artix iniciado" "$frase" -i face-cool -t 5000
