#!/usr/bin/env bash
# Quita code-t. No toca ~/.config/nvim ni los paquetes de dnf.
#
# Los símbolos de Bash se explican al principio de bin/code-t.
#
# Modo estricto: si algo falla, se para.
set -euo pipefail

# Pregunta de sí o no. Cualquier cosa que no empiece por s cuenta como "no".
preguntar() { local r=''; read -rp "$1 [s/N] " r || true; [[ "$r" == [sS]* ]]; }

# Qué conda tiene el entorno (lo apunta code-t al arrancar); se lee antes de borrar.
# Se lee ahora porque la carpeta de caché se borra más abajo.
base="$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/code-t/conda-base" 2>/dev/null || true)"

# Pide permiso. Si dices que no, termina sin tocar nada.
preguntar "¿Quitar code-t (configuración, plugins y comando)?" || exit 0
# Borra las cuatro carpetas de code-t, por este orden:
#   1. la configuración
#   2. los plugins y servidores
#   3. tus preferencias, el historial y las copias de recuperación
#   4. los datos temporales
# "--" indica que lo que sigue son nombres, no opciones. "\" une las líneas.
rm -rf -- "${XDG_CONFIG_HOME:-$HOME/.config}/code-t" \
          "${XDG_DATA_HOME:-$HOME/.local/share}/code-t" \
          "${XDG_STATE_HOME:-$HOME/.local/state}/code-t" \
          "${XDG_CACHE_HOME:-$HOME/.cache}/code-t"
# Borra el comando.
rm -f -- "$HOME/.local/bin/code-t"
# Lo confirma.
echo "code-t quitado."

# Si el entorno conda existe...
if [[ -d "$base/envs/code-terminal/conda-meta" ]] &&
   # ...pregunta aparte, porque es lo que más ocupa y puede tener cosas tuyas.
   preguntar "¿Borrar también el entorno conda code-terminal y TODO lo que contiene?"; then
  # Solo con un "sí", lo borra con el mismo conda que lo creó.
  "$base/bin/conda" env remove -y -p "$base/envs/code-terminal"
fi
