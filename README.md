[README.md](https://github.com/user-attachments/files/28425793/README.md)
# Dotfiles — nest

Configuración personal de mi escritorio Artix Linux + OpenRC.

## Contenido

| Directorio | Descripción |
|------------|-------------|
| `sway/` | Configuración de Sway (WM principal) |
| `hyprland/` | Configuración de Hyprland (solo para juegos) |
| `waybar/` | Barra con módulos para Sway y Hyprland |
| `mako/` | Notificaciones |

## Filosofía

- **Minimalismo funcional**: cada línea tiene un propósito, nada decorativo sin razón.
- **Portabilidad**: las configs deben funcionar en cualquier máquina similar con mínimos ajustes.
- **Documentación interna**: todo archivo está comentado en español para entender qué hace cada parte sin tener que buscar en wikis.
- **Sin magia**: no se usan generadores, symlinks complejos ni herramientas que oculten lo que realmente está pasando.
- **Rendimiento sobre estética**: los efectos visuales se justifican solo si no comprometen recursos del sistema.

## Sway vs Hyprland

Uso **Sway** como WM principal del día a día. Es estable, predecible y consume menos recursos.

**Hyprland** está configurado solo por si acaso, principalmente para jugar. Algunos juegos tienen menos problemas gráficos con Hyprland que con Sway. No es mi WM diario.

## Instalación

> ⚠️ **No hay script de instalación todavía.**  
> La instalación es manual para que sepas exactamente qué se copia y dónde va cada cosa.

```bash
# Respalda tus configs actuales
mv ~/.config/sway ~/.config/sway.bak
mv ~/.config/waybar ~/.config/waybar.bak
mv ~/.config/mako ~/.config/mako.bak
mv ~/.config/hypr ~/.config/hypr.bak

# Copia las nuevas
cp -r sway ~/.config/
cp -r waybar ~/.config/
cp -r mako ~/.config/
cp -r hypr ~/.config/
```

Dependencias mínimas: `sway` / `hyprland`, `waybar`, `mako`, `kitty`, `rofi`, `fzf`, `swaybg`,`pulseaudio` (o `pipewire-pulse`).

Bueno el script esta en desarrollo usalo pero considera que aun esta en beta

## Notas

- Waybar está configurado para funcionar tanto en Sway como en Hyprland (los módulos se cargan según el compositor activo).
- El script `network-menu.sh` necesita `connmanctl` (ConnMan) para gestionar redes Wi-Fi.
- El script `power-profile.sh` necesita `cpupower` + sudoers configurado para escribir en sysfs.
