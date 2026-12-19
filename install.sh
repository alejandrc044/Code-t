#!/usr/bin/env bash
# Instala code-t. Se puede ejecutar varias veces sin problema.
set -euo pipefail

proyecto="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="${XDG_CONFIG_HOME:-$HOME/.config}/code-t"

paso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
aviso() { printf '\033[1;33m[aviso] %s\033[0m\n' "$*"; }
preguntar() { local r=''; read -rp "$1 [s/N] " r || true; [[ "$r" == [sS]* ]]; }

# Puede haber varios conda: se prefiere el que ya tenga el entorno y, si ninguno
# lo tiene, el primero en el que se pueda escribir.
conda='' base=''
for c in "${CONDA_EXE:-conda}" conda "$HOME"/{miniconda3,miniforge3,anaconda3}/bin/conda; do
  b="$("$c" info --base 2>/dev/null)" || continue
  if [[ -d "$b/envs/code-terminal/conda-meta" ]]; then conda="$c" base="$b"; break; fi
  if [[ -z "$conda" && -w "$b" ]]; then conda="$c" base="$b"; fi
done
[[ -n "$conda" ]] || { echo "No encuentro un conda en el que pueda crear entornos." >&2; exit 1; }

paso "1/5 Entorno conda code-terminal"
paquetes=('nvim>=0.12' nodejs git ripgrep fd-find c-compiler 'tree-sitter-cli>=0.26.1' python)
accion=create
[[ -d "$base/envs/code-terminal/conda-meta" ]] && accion=install
"$conda" "$accion" -y -p "$base/envs/code-terminal" -c conda-forge --override-channels "${paquetes[@]}"

paso "2/5 Portapapeles"
if command -v wl-copy >/dev/null || command -v xclip >/dev/null; then
  echo "Ya tienes wl-clipboard o xclip."
elif preguntar "Falta wl-clipboard. ¿Ejecuto 'sudo dnf install wl-clipboard'?"; then
  sudo dnf install wl-clipboard
else
  aviso "Sin wl-clipboard no podrás copiar y pegar con otros programas."
fi

paso "3/5 Configuración en $config"
if [[ -d "$config" ]] && ! diff -rq "$proyecto/config" "$config" >/dev/null; then
  copia="$config.copia-$(date +%Y%m%d-%H%M%S)"
  mv "$config" "$copia"
  aviso "Tu configuración anterior está en $copia"
fi
mkdir -p "$config"
cp -r "$proyecto/config/." "$config/"

paso "4/5 Comando code-t"
install -Dm755 "$proyecto/bin/code-t" "$HOME/.local/bin/code-t"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) echo "~/.local/bin está en el PATH." ;;
  *) aviso "Añade esto a ~/.bashrc:  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

paso "5/5 Plugins y servidores de lenguaje (tarda unos minutos)"
registro="$(mktemp --suffix=-code-t.log)"
if ! { "$HOME/.local/bin/code-t" --headless "+Lazy! restore" +qa &&
       "$HOME/.local/bin/code-t" --headless "+lua require('code-t.lenguajes').instalar(true)" +qa
     } >"$registro" 2>&1; then
  tail -20 "$registro"
  echo "La instalación ha fallado. Registro completo: $registro" >&2
  exit 1
fi
rm -f "$registro"

if ! fc-list | grep -i 'nerd font' >/dev/null; then
  aviso "No tienes ninguna Nerd Font: los iconos no se verán bien."
  if preguntar "¿Descargo JetBrainsMono Nerd Font en ~/.local/share/fonts?"; then
    fuentes="$HOME/.local/share/fonts/JetBrainsMono"
    mkdir -p "$fuentes"
    curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz | tar -xJ -C "$fuentes"
    fc-cache -f "$fuentes"
    echo "Elígela en las preferencias de tu terminal."
  fi
fi

paso "Listo. Prueba: code-t archivo.py"
