#!/usr/bin/env bash
# Instala code-t. Se puede ejecutar varias veces sin problema.
#
# Los símbolos de Bash se explican al principio de bin/code-t.
#
# Modo estricto: si algo falla, se para en vez de seguir a medias.
set -euo pipefail

# Carpeta donde está este script, se ejecute desde donde se ejecute.
proyecto="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Dónde se instala la configuración: ~/.config/code-t
config="${XDG_CONFIG_HOME:-$HOME/.config}/code-t"

# Escribe el título de cada paso. \033[1;34m es azul en negrita; \033[0m lo quita.
paso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
# Escribe un aviso en amarillo.
aviso() { printf '\033[1;33m[aviso] %s\033[0m\n' "$*"; }
# Hace una pregunta de sí o no. Solo vale "sí" si la respuesta empieza por s o S.
# Si no hay nadie para contestar, cuenta como "no".
preguntar() { local r=''; read -rp "$1 [s/N] " r || true; [[ "$r" == [sS]* ]]; }

# Puede haber varios conda: se prefiere el que ya tenga el entorno y, si ninguno
# lo tiene, el primero en el que se pueda escribir.
# Empiezan vacías: todavía no se ha encontrado ninguno.
conda='' base=''
# Prueba cada conda posible.
for c in "${CONDA_EXE:-conda}" conda "$HOME"/{miniconda3,miniforge3,anaconda3}/bin/conda; do
  # Pregunta su carpeta. Si no existe, pasa al siguiente.
  b="$("$c" info --base 2>/dev/null)" || continue
  # Si ya tiene el entorno, se queda con este y deja de buscar.
  if [[ -d "$b/envs/code-terminal/conda-meta" ]]; then conda="$c" base="$b"; break; fi
  # Si no, guarda el primero en el que se pueda escribir (-w), por si acaso.
  if [[ -z "$conda" && -w "$b" ]]; then conda="$c" base="$b"; fi
done
# Si no ha encontrado ninguno (-n = "no está vacía"), lo dice y termina.
[[ -n "$conda" ]] || { echo "No encuentro un conda en el que pueda crear entornos." >&2; exit 1; }

# PASO 1: el entorno conda y los programas que van dentro.
paso "1/5 Entorno conda code-terminal"
# Lo que se instala:
#   nvim             el editor                nodejs        para varios servidores
#   git              descarga los plugins     ripgrep       busca texto
#   fd-find          busca archivos           c-compiler    compila los colores
#   tree-sitter-cli  prepara los colores      python        para algunos servidores
paquetes=('nvim>=0.12' nodejs git ripgrep fd-find c-compiler 'tree-sitter-cli>=0.26.1' python
          #   go-nocgo         lo necesita el de Go     jdtls         el servidor de Java
          #   clang-tools      trae clangd, el servidor de C y C++
          go-nocgo jdtls clang-tools)  # servidores de Go, Java y C/C++
# Si el entorno no existe, hay que crearlo...
accion=create
# ...y si ya existe, solo se instala lo que falte dentro.
[[ -d "$base/envs/code-terminal/conda-meta" ]] && accion=install
# Ejecuta conda. -y: sin preguntar. -p: en qué carpeta. -c conda-forge: de qué
# catálogo. --override-channels: solo de ese catálogo.
"$conda" "$accion" -y -p "$base/envs/code-terminal" -c conda-forge --override-channels "${paquetes[@]}"

# PASO 2: el programa que comunica code-t con el portapapeles.
paso "2/5 Portapapeles"
# ¿Está wl-copy (Wayland) o xclip (X11)? Con uno basta.
if command -v wl-copy >/dev/null || command -v xclip >/dev/null; then
  # Sí: no hay que hacer nada.
  echo "Ya tienes wl-clipboard o xclip."
else
  # No: busca el instalador de paquetes de tu distribución.
  # apt = Ubuntu y Debian, dnf = Fedora, pacman = Arch, zypper = openSUSE.
  # ${g%% *} es la primera palabra de cada opción (el nombre del programa).
  instalar=''
  for g in 'apt install' 'dnf install' 'pacman -S' 'zypper install'; do
    if command -v "${g%% *}" >/dev/null; then instalar="sudo $g wl-clipboard"; break; fi
  done
  # Si lo encuentra, pide permiso antes de usar sudo, y solo entonces lo instala.
  if [[ -n "$instalar" ]] && preguntar "Falta wl-clipboard. ¿Ejecuto '$instalar'?"; then
    $instalar
  # Si dices que no, o no lo encuentra, sigue igualmente.
  else
    # Pero avisa de lo que no funcionará.
    aviso "Sin wl-clipboard (o xclip) no podrás copiar y pegar con otros programas."
  fi
fi

# PASO 3: copiar la configuración a su sitio.
paso "3/5 Configuración en $config"
# Si ya hay una configuración (-d) y es distinta de la del proyecto...
if [[ -d "$config" ]] && ! diff -rq "$proyecto/config" "$config" >/dev/null; then
  # ...le prepara un nombre con la fecha y la hora...
  copia="$config.copia-$(date +%Y%m%d-%H%M%S)"
  # ...y la aparta con ese nombre, sin borrarla.
  mv "$config" "$copia"
  # Dice dónde ha quedado.
  aviso "Tu configuración anterior está en $copia"
fi
# Crea la carpeta si no existe.
mkdir -p "$config"
# Copia todo lo de config/ dentro.
cp -r "$proyecto/config/." "$config/"

# PASO 4: instalar el comando para poder escribir "code-t".
paso "4/5 Comando code-t"
# Copia el comando. -D crea la carpeta si falta; 755 permite ejecutarlo.
install -Dm755 "$proyecto/bin/code-t" "$HOME/.local/bin/code-t"
# ¿Está ~/.local/bin en el PATH? Si no, la terminal no encontraría code-t.
case ":$PATH:" in
  # Sí está.
  *":$HOME/.local/bin:"*) echo "~/.local/bin está en el PATH." ;;
  # No está: se ofrece a añadirlo al final de ~/.bashrc, que lee cada terminal nueva.
  *) if preguntar "La terminal no encontrará code-t. ¿Añado ~/.local/bin al PATH en ~/.bashrc?"; then
       echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
       aviso "Hecho. Abre una terminal nueva para poder escribir code-t."
     else
       aviso "Añade esto a ~/.bashrc:  export PATH=\"\$HOME/.local/bin:\$PATH\""
     fi ;;
esac

# PASO 5: descargar las piezas del editor.
paso "5/5 Plugins y servidores de lenguaje (tarda unos minutos)"
# Crea un archivo temporal para guardar los mensajes, que son muchos.
registro="$(mktemp --suffix=-code-t.log)"
# Primero, los plugins. "--headless" es sin pantalla. "Lazy! restore" instala las
# versiones exactas de lazy-lock.json, y "+qa" cierra al terminar.
if ! { "$HOME/.local/bin/code-t" --headless "+Lazy! restore" +qa &&
       # Después, los servidores y los colores, esperando a que acaben (true).
       "$HOME/.local/bin/code-t" --headless "+lua require('code-t.lenguajes').instalar(true)" +qa
     # Toda la salida va al archivo temporal. El "!" del principio significa "si falla".
     } >"$registro" 2>&1; then
  # Enseña las últimas 20 líneas, donde suele estar el motivo.
  tail -20 "$registro"
  # Dice dónde está el registro entero.
  echo "La instalación ha fallado. Registro completo: $registro" >&2
  # Termina con error.
  exit 1
fi
# Todo bien: el registro ya no hace falta.
rm -f "$registro"

# fc-list muestra las fuentes instaladas y grep busca una "Nerd Font" entre ellas.
# Sin fc-list (fontconfig) no hay escritorio, por ejemplo al entrar por SSH: la
# fuente la pone el ordenador que muestra la terminal, así que se salta este paso.
if command -v fc-list >/dev/null && ! fc-list | grep -i 'nerd font' >/dev/null; then
  # No hay ninguna: avisa.
  aviso "No tienes ninguna Nerd Font: los iconos no se verán bien."
  # Ofrece descargar una.
  if preguntar "¿Descargo JetBrainsMono Nerd Font en ~/.local/share/fonts?"; then
    # Carpeta de fuentes del usuario: no necesita sudo.
    fuentes="$HOME/.local/share/fonts/JetBrainsMono"
    # La crea.
    mkdir -p "$fuentes"
    # curl la descarga y tar la descomprime al vuelo en esa carpeta.
    curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz | tar -xJ -C "$fuentes"
    # Avisa al sistema de que hay fuentes nuevas.
    fc-cache -f "$fuentes"
    # La fuente hay que elegirla en el terminal: un programa no puede hacerlo por ti.
    echo "Elígela en las preferencias de tu terminal."
  fi
fi

# Terminado.
paso "Listo. Prueba: code-t archivo.py"
