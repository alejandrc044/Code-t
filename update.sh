#!/usr/bin/env bash
# Actualiza code-t: el propio code-t (si viene de un repositorio con remoto),
# los programas del entorno conda, los plugins, los servidores de lenguaje y
# los colores. Se puede ejecutar cuando quieras.
#
# Funciona en cualquier distribución de Linux: solo usa Bash y conda, nunca
# el gestor de paquetes del sistema (dnf, apt, pacman...) ni sudo.
#
# Los símbolos de Bash se explican al principio de bin/code-t.

# Todo va entre llaves: Bash lee el bloque entero antes de empezar, así que
# si el paso 1 trae una versión nueva de este archivo, no se mezclan las dos.
{
# Para en el primer error, con variables sin definir o con fallos dentro de "|".
set -euo pipefail

# Carpeta del proyecto: donde está este archivo.
proyecto="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Carpeta de la configuración instalada (la que lee el editor).
config="${XDG_CONFIG_HOME:-$HOME/.config}/code-t"
# El comando code-t instalado.
code_t="$HOME/.local/bin/code-t"

# Escribe el título de un paso en azul.
paso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
# Escribe un aviso en amarillo.
aviso() { printf '\033[1;33m[aviso] %s\033[0m\n' "$*"; }
# Ejecuta una orden de code-t sin pantalla y guarda lo que escribe en un registro.
# Si falla, enseña el final del registro y para.
sin_pantalla() {
  # Archivo temporal para el registro. Las X se cambian por letras al azar.
  local registro; registro="$(mktemp "${TMPDIR:-/tmp}/code-t.XXXXXX")"
  # --headless: sin pantalla. "$@" son las órdenes que recibe la función.
  if ! "$code_t" --headless "$@" >"$registro" 2>&1; then
    # Las últimas 20 líneas suelen decir qué ha pasado.
    tail -20 "$registro"
    echo "La actualización ha fallado. Registro completo: $registro" >&2
    exit 1
  fi
  # Todo bien: el registro ya no hace falta.
  rm -f "$registro"
}

# Busca el entorno conda code-terminal, igual que bin/code-t.
# Prueba el conda activo y las carpetas de instalación más comunes.
conda='' base=''
for c in "${CONDA_EXE:-conda}" conda "$HOME"/{miniconda3,miniforge3,anaconda3}/bin/conda; do
  # Pregunta a ese conda dónde vive. Si no existe, prueba el siguiente.
  b="$("$c" info --base 2>/dev/null)" || continue
  # Se queda con el primero que tenga el entorno.
  if [[ -d "$b/envs/code-terminal/conda-meta" ]]; then conda="$c" base="$b"; break; fi
done
# Sin entorno no hay nada que actualizar: primero hay que instalar.
if [[ -z "$conda" || ! -x "$code_t" ]]; then
  echo "code-t no está instalado. Ejecuta primero ./install.sh" >&2
  exit 1
fi
entorno="$base/envs/code-terminal"

paso "1/5 Código de code-t"
# Usa el git del entorno conda, que existe en cualquier distribución.
git=("$entorno/bin/git" -C "$proyecto")
# @{u} es la rama remota de la que viene esta. Sin remoto no hay nada que bajar.
if "${git[@]}" rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
  # La actualización anterior cambió lazy-lock.json y git lo tomaría por un cambio tuyo
  # que impide bajar el nuevo. Se deja como estaba: el paso 4 lo vuelve a escribir.
  "${git[@]}" checkout -- config/lazy-lock.json
  # --ff-only: solo baja cambios si no chocan con los tuyos. Si chocan, avisa y sigue.
  # Apunta la huella de este archivo antes de bajar, para saber si cambia.
  antes="$(cksum < "$proyecto/update.sh")"
  "${git[@]}" pull --ff-only || aviso "No he podido bajar cambios: tienes cambios propios. Sigo con lo demás."
  # Si ha llegado un update.sh nuevo, lo arranca en lugar de seguir con este viejo.
  # exec cambia este programa por el nuevo. No se repite: la segunda vez no baja nada.
  if [[ "$(cksum < "$proyecto/update.sh")" != "$antes" ]]; then
    echo "Ha llegado una versión nueva de update.sh: la arranco."
    exec bash "$proyecto/update.sh"
  fi
else
  echo "Este proyecto no tiene repositorio remoto: se usa el código tal como está."
fi

paso "2/5 Programas del entorno conda"
# --all: pone al día todos los programas del entorno, solo desde conda-forge.
"$conda" update -y -p "$entorno" -c conda-forge --override-channels --all

paso "3/5 Lo que traiga de nuevo esta versión (install.sh)"
# install.sh instala lo que falte: programas de conda que la versión nueva use
# por primera vez, la configuración, el comando, plugins y servidores. Lo que ya
# está bien no lo toca, y solo pregunta si falta algo (portapapeles, PATH, fuente).
"$proyecto/install.sh"

paso "4/5 Plugins"
# "Lazy! sync": baja la última versión de cada plugin y espera a que acabe (el "!").
sin_pantalla "+Lazy! sync" +qa
# lazy apunta las versiones nuevas en lazy-lock.json. Se copia al proyecto para que
# install.sh instale estas mismas, y para poder volver atrás con git.
cp "$config/lazy-lock.json" "$proyecto/config/lazy-lock.json"

paso "5/5 Servidores de lenguaje y colores (tarda unos minutos)"
# Llama a la función actualizar de lenguajes.lua.
sin_pantalla "+lua require('code-t.lenguajes').actualizar()" +qa

paso "Listo. code-t está al día."
# Explica cómo deshacer, por si una versión nueva de un plugin falla.
echo "Si algo falla tras actualizar: git checkout config/lazy-lock.json && ./install.sh"
exit
}
