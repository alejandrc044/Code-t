#!/usr/bin/env bash
# Quita code-t. No toca ~/.config/nvim ni los paquetes de dnf.
set -euo pipefail

preguntar() { local r=''; read -rp "$1 [s/N] " r || true; [[ "$r" == [sS]* ]]; }

# Qué conda tiene el entorno (lo apunta code-t al arrancar); se lee antes de borrar.
base="$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/code-t/conda-base" 2>/dev/null || true)"

preguntar "¿Quitar code-t (configuración, plugins y comando)?" || exit 0
rm -rf -- "${XDG_CONFIG_HOME:-$HOME/.config}/code-t" \
          "${XDG_DATA_HOME:-$HOME/.local/share}/code-t" \
          "${XDG_STATE_HOME:-$HOME/.local/state}/code-t" \
          "${XDG_CACHE_HOME:-$HOME/.cache}/code-t"
rm -f -- "$HOME/.local/bin/code-t"
echo "code-t quitado."

if [[ -d "$base/envs/code-terminal/conda-meta" ]] &&
   preguntar "¿Borrar también el entorno conda code-terminal y TODO lo que contiene?"; then
  "$base/bin/conda" env remove -y -p "$base/envs/code-terminal"
fi
