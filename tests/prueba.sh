#!/usr/bin/env bash
# Comprueba code-t enviándole teclas y mirando qué ha pasado. El arranque se
# prueba sin pantalla (headless); el resto, en un pseudoterminal, porque sin
# pantalla Neovim no espera la respuesta de las preguntas.
#
# Los símbolos de Bash se explican al principio de bin/code-t.
#
# Aquí no se usa -e: si una comprobación falla, hay que seguir con las demás.
set -uo pipefail
# En /tmp no: Neovim no recuerda posiciones de archivos de ahí.
# dir: carpeta temporal. s: "enchufe" (socket) para hablar con Neovim.
# fallos: cuántos van. pid: número del programa abierto.
dir="$(mktemp -d /var/tmp/code-t-XXXXXX)"; s="$dir/s"; fallos=0; pid=''
# Si code-t no arranca, no hay nada que probar. De paso apunta dónde está conda.
code-t --version >/dev/null || exit 1
# Ruta del Neovim del entorno. Se usa para enviar órdenes al que se está probando.
nvim="$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/code-t/conda-base")/envs/code-terminal/bin/nvim"
# Al terminar, pase lo que pase, cierra lo abierto y borra la carpeta temporal.
trap 'kill $pid 2>/dev/null; rm -rf "$dir"' EXIT
# Carpeta donde está este archivo.
pruebas="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Las preferencias de la prueba van a la carpeta temporal.
export XDG_STATE_HOME="$dir/state" # no tocar las preferencias de quien prueba
# Trabaja dentro de ella.
cd "$dir"

# Abre code-t con los datos que se le den y espera a que esté listo.
abrir() {
  # Borra el enchufe anterior.
  rm -f "$s"
  # Sin pantalla: guarda lo que escriba en "salida". "&" lo deja funcionando al lado.
  if [[ "$1" == --headless ]]; then code-t --listen "$s" "$@" >"$dir/salida" 2>&1 & pid=$!
  # Con pantalla simulada: Python crea un terminal falso para que Neovim se comporte
  # como en uno de verdad.
  else python3 -c 'import pty, sys; pty.spawn(sys.argv[1:])' code-t --listen "$s" "$@" </dev/null >/dev/null 2>&1 & pid=$!
  fi
  # Espera hasta 5 segundos a que aparezca el enchufe, y 2 más a que cargue todo.
  for _ in {1..50}; do [[ -S "$s" ]] && break; sleep .1; done; sleep 2
}
# Envía teclas al editor y espera un poco (0,4 segundos si no se dice otra cosa).
teclas() { "$nvim" --server "$s" --remote-send "$1"; sleep "${2:-.4}"; }
# Pregunta algo al editor y escribe la respuesta.
ver() { "$nvim" --server "$s" --remote-expr "$1" 2>&1; }
# Lo mismo, pero la pregunta está en Lua.
lua() { ver "luaeval('$1')"; }
es() { # es <qué se prueba> <obtenido> <esperado>
  # Compara lo obtenido con lo esperado. Si es igual, "ok".
  if [[ "$2" == "$3" ]]; then echo "  ok     $1"
  # Si no, enseña la diferencia y suma un fallo.
  else echo "  FALLO  $1: esperaba [$3], hay [$2]"; fallos=$((fallos+1)); fi
}
# ¿Sigue abierto el editor?
vivo() { [[ -S "$s" ]] && echo si || echo no; } # Neovim borra su socket al salir
# Todo el texto del archivo, con las líneas separadas por "|".
texto() { ver 'join(getline(1,"$"),"|")'; }
# Borra todo el texto: selecciona todo y pulsa Retroceso.
vaciar() { teclas '<C-a><BS>'; }

# PARTE 1: que arranque bien y funcionen errores y sugerencias.
echo "Arranque"
# Abre un archivo que todavía no existe.
abrir --headless test.py
# No debe haber escrito ningún mensaje de error.
es "sin errores al cargar" "$(cat "$dir/salida")" ""
# El Neovim que funciona es el de conda, no el del sistema.
es "nvim del entorno conda" "$(ver 'v:progpath')" "$(readlink -f "$nvim")"
# El tema está puesto.
es "tema" "$(ver 'g:colors_name')" "vscode"
# 'i' es el modo de escribir.
es "empieza escribiendo" "$(ver 'mode()')" "i"
# Escribe un código con un error a propósito y espera a pyright.
teclas 'import os<CR>x = no_existe' 6
# El servidor de Python está conectado.
es "pyright conectado" "$(lua 'vim.lsp.get_clients({bufnr=0})[1].name')" "pyright"
# Ha encontrado al menos un error.
es "pyright avisa del error" "$(lua '#vim.diagnostic.get(0) > 0')" "true"
# Usa el Python de quien abre code-t.
es "Python del usuario" "$(lua 'vim.lsp.get_clients({bufnr=0})[1].settings.python.pythonPath')" "$(command -v python3 || command -v python)"
# treesitter está dando color.
es "colores de sintaxis" "$(lua 'vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil')" "true"
# Escribe el principio de una función.
teclas '<CR>os.getc' 2
# Ha salido el menú.
es "menú de sugerencias" "$(lua 'require("blink.cmp").is_visible()')" "true"
# Acepta con Tab.
teclas '<Tab>' 1
# Se ha completado el nombre.
es "Tab acepta la sugerencia" "$(ver 'getline(".")=~"^os.getcwd"')" "1"

# Sale y borra el archivo para empezar limpio.
teclas '<C-k>'; teclas '/exit<CR>' 1; rm -f test.py

# PARTE 2: escribir, copiar, deshacer, comentar...
echo "Edición"
# Esta vez con pantalla simulada.
abrir test.py
# Escribe tres palabras.
vaciar; teclas 'uno dos tres' 1
# Al deshacer se va solo la última.
teclas '<C-z>'; es "Ctrl+Z deshace por pasos" "$(texto)" "uno dos"
# Al rehacer vuelve.
teclas '<C-y>'; es "Ctrl+Y rehace" "$(texto)" "uno dos tres"
# Escribe tres letras.
vaciar; teclas 'abc'
# Selecciona dos y escribe encima: se sustituyen.
teclas '<S-Left><S-Left>Z'; es "Shift+flechas y escribir sustituye" "$(texto)" "aZ"
# No se ha quedado en otro modo.
es "sigue escribiendo" "$(ver 'mode()')" "i"
# Pone algo en el portapapeles y mira si se puede leer.
lua 'vim.fn.setreg("+", "pegado")' >/dev/null; antes="$(ver 'getreg("+")')"
# Si hay portapapeles, prueba copiar, cortar y pegar.
if [[ "$antes" == pegado ]]; then
  # Pega lo que se puso antes.
  vaciar; teclas '<C-v>'; es "Ctrl+V pega" "$(texto)" "pegado"
  # Selecciona hasta el principio, copia, va al final y pega.
  vaciar; teclas 'hola mundo<S-Home><C-c><End> <C-v>'; es "Ctrl+C copia" "$(texto)" "hola mundo hola mundo"
  # Selecciona todo y corta: queda vacío.
  teclas '<C-a><C-x>'; es "Ctrl+X corta" "$(texto)" ""
  # Lo cortado está en el portapapeles.
  teclas '<C-v>'; es "y se puede pegar" "$(texto)" "hola mundo hola mundo"
  # Pega con una letra seleccionada: la sustituye.
  vaciar; teclas 'abc<S-Left><C-v>'; es "Ctrl+V sustituye la selección" "$(texto)" "abhola mundo hola mundo"
# En un sistema sin portapapeles, lo dice y sigue.
else echo "  --     portapapeles no disponible, sin probar"; fi
# Comenta dos líneas a la vez.
vaciar; teclas 'a = 1<CR>b = 2<C-a><C-/>'; es "Ctrl+/ comenta la selección" "$(texto)" "# a = 1|# b = 2"
# La segunda vez, quita los comentarios.
teclas '<C-a><C-/>'; es "Ctrl+/ descomenta" "$(texto)" "a = 1|b = 2"
# Añade 4 espacios a las dos líneas.
teclas '<C-a><Tab>'; es "Tab sangra" "$(texto)" "    a = 1|    b = 2"
# Los quita.
teclas '<C-a><S-Tab>'; es "Shift+Tab quita sangría" "$(texto)" "a = 1|b = 2"
# Reemplaza con símbolos especiales (. & /), que deben tratarse como texto normal.
# La "a" final contesta "todas".
vaciar; teclas 'x.y x.y xzy<C-h>x.y<CR>&/b<CR>a' 1; es "Ctrl+H reemplaza texto literal" "$(texto)" "&/b &/b xzy"
# Elige las dos "pan", escribe "miel" letra a letra y pulsa Esc.
vaciar; teclas 'pan sal pan<Home><C-d>' .8; teclas '<C-d>' .8; for l in m i e l; do teclas $l .15; done; sleep .4; teclas '<Esc>' .6; teclas '<Esc>' .6
# Han cambiado las dos.
es "Ctrl+D cambia varias a la vez" "$(texto)" "miel sal miel"
# Y ha vuelto al modo de escribir.
es "y vuelve a escribir" "$(ver 'mode()')" "i"

# PARTE 3: guardar, los comandos "/" y las preguntas al salir.
echo "Guardar y barra de comandos"
# Escribe /exit dentro del código.
vaciar; teclas '# /exit'
# El editor sigue abierto.
es "/exit en el código no sale" "$(vivo)" "si"
# Guarda y mira el archivo del disco.
teclas '<C-s>'; es "Ctrl+S guarda" "$(cat test.py)" "# /exit"
# Añade una línea y guarda con la barra de comandos.
teclas '<CR>fin'; teclas '<C-k>'; teclas '/save<CR>'; es "/save guarda" "$(tail -1 test.py | grep -c fin)" "1"
# Vacía el registro de búsquedas de Vim, para la prueba de dos líneas más abajo.
lua 'vim.fn.setreg("/", "")' >/dev/null
# Un comando inventado no cierra el editor.
teclas '<Esc>'; teclas '/nada<CR>'; es "comando desconocido no sale" "$(vivo)" "si"
# Y tampoco ha hecho una búsqueda: el registro sigue vacío.
es "no se lanza ninguna búsqueda" "$(ver 'getreg("/")')" ""
# La ayuda incluye /exit.
teclas '<F1>'; es "F1 muestra /exit" "$(ver 'search("/exit","nw")>0')" "1"
# Se cierra y vuelve al archivo.
teclas '<Esc>'; es "Esc cierra la ayuda" "$(ver 'expand("%:t")')" "test.py"
# Con cambios, pregunta. "c" es cancelar: sigue abierto.
teclas 'cambio<C-k>'; teclas '/exit<CR>'; teclas 'c'; es "/exit con cambios: Cancelar" "$(vivo)" "si"
# "s" es salir sin guardar: se cierra.
teclas '<Esc>'; teclas '/exit<CR>'; teclas 's' 1; es "/exit con cambios: Salir sin guardar" "$(vivo)" "no"
# El cambio no está en el disco.
es "y no los guarda" "$(grep -c cambio test.py)" "0"
# "g" es guardar y salir: se cierra y el cambio está.
abrir test.py; teclas 'G1<C-k>'; teclas '/exit<CR>'; teclas 'g' 1; es "/exit con cambios: Guardar" "$(vivo)$(grep -c G1 test.py)" "no1"
# Sin cambios, sale sin preguntar.
abrir test.py; teclas '<Esc>'; teclas '/exit<CR>' 1; es "/exit sin cambios cierra" "$(vivo)" "no"

# PARTE 4: explorador, pestañas, terminal y buscador.
echo "Paneles"
# Crea una carpeta con dos archivos.
mkdir -p carpeta; echo 1 > carpeta/a.txt; echo 2 > carpeta/b.txt
# La abre.
abrir carpeta/
# Cuenta los paneles del explorador: tiene que haber uno.
es "carpeta: explorador abierto" "$(lua '#vim.tbl_filter(function(w) return vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" end, vim.api.nvim_list_wins())')" "1"
# Está dentro de la carpeta.
es "carpeta: es la actual" "$(ver 'fnamemodify(getcwd(),":t")')" "carpeta"
# Al cerrar el explorador queda un solo panel.
teclas '<C-b>' .8; es "Ctrl+B lo cierra" "$(ver 'winnr("$")')" "1"
# Abre los dos archivos y pasa de uno a otro.
ver 'execute("edit a.txt | edit b.txt")' >/dev/null; sleep 1; teclas '<C-PageDown>'; es "cambia de pestaña" "$(ver 'expand("%:t")')" "a.txt"
# Cierra uno: queda el otro.
teclas '<C-w>'; es "Ctrl+W cierra la pestaña" "$(ver 'expand("%:t")')" "b.txt"
# Abre la terminal de abajo.
teclas '<C-ñ>' 1; es "terminal integrada" "$(ver '&buftype')" "terminal"
# La misma tecla la cierra.
teclas '<C-ñ>' .8; es "y se cierra" "$(ver 'expand("%:t")')" "b.txt"
# Ctrl+Tab abre el selector: el explorador en una ventana flotante (true = flota).
flotante='vim.bo.filetype .. ":" .. tostring(vim.api.nvim_win_get_config(0).relative ~= "")'
teclas '<C-Tab>' 1; es "Ctrl+Tab abre el selector" "$(lua "$flotante")" "neo-tree:true"
# Esc lo cierra y vuelve al archivo.
teclas '<Esc>' .6; es "Esc cierra el selector" "$(ver 'expand("%:t")')" "b.txt"
# Ctrl+Tab otra vez lo abre, y otra vez lo cierra.
teclas '<C-Tab>' 1; teclas '<C-Tab>' .6; es "Ctrl+Tab lo cierra" "$(ver 'expand("%:t")')" "b.txt"
# Alt+A hace lo mismo (para Konsole, que se queda Ctrl+Tab).
teclas '<A-a>' 1; es "Alt+A abre el selector" "$(lua "$flotante")" "neo-tree:true"
teclas '<A-a>' .6; es "Alt+A lo cierra" "$(ver 'expand("%:t")')" "b.txt"
# Con las flechas sube de b.txt a a.txt y Enter lo abre (y el selector se cierra).
teclas '<C-Tab>' 1; teclas '<Up><CR>' .8; es "flecha y Enter abren" "$(ver 'expand("%:t")') $(lua "$flotante")" "a.txt text:false"
# Abre el buscador de archivos.
teclas '<C-p>' 1; es "Ctrl+P buscador" "$(ver '&filetype')" "TelescopePrompt"
# Esc lo cierra.
teclas '<Esc>'; es "Esc lo cierra" "$(ver 'expand("%:t")')" "a.txt"
# Sale del editor.
teclas '<C-q>' 1; es "Ctrl+Q sale" "$(vivo)" "no"

# PARTE 5: los comandos nuevos, y que se recuerden las preferencias.
echo "Comandos, temas e idiomas"
# Ejecuta traducciones.lua, que escribe lo que falte por traducir.
es "todo está traducido" "$(code-t --headless "+luafile $pruebas/traducciones.lua" +qa 2>&1)" ""
# Crea un archivo de tres líneas.
printf 'uno = 1\ndos = 2\ntres = 3\n' > pos.py
# Abre la barra, escribe un comando y pulsa Enter.
comando() { teclas '<C-k>'; teclas "$1<CR>" "${2:-.6}"; }
# Abre el archivo.
abrir pos.py
# La primera vez, el tema es el de VSCode.
es "tema por defecto" "$(ver 'g:colors_name')" "vscode"
# Cambia de tema con la opción escrita.
comando '/tema dracula'; es "/tema dracula" "$(ver 'g:colors_name')" "dracula"
# También con el nombre inglés del comando.
comando '/theme catppuccin'; es "/theme (nombre inglés)" "$(ver 'g:colors_name =~ "^catppuccin"')" "1"
# El tema claro tiene fondo claro.
comando '/tema claro'; es "/tema claro" "$(ver '&background')" "light"
# El de Konsole es oscuro y no tiene color de fondo. Con un esquema claro en
# Konsole, esta comprobación daría "light".
comando '/tema konsole'; es "/tema konsole: fondo del terminal" "$(ver '&background . synIDattr(hlID("Normal"),"bg")')" "dark"
# Sin opción, sale la lista.
comando '/tema' 1; es "/tema a secas pregunta" "$(ver '&filetype')" "TelescopePrompt"
# Escribe para filtrar y elige con Enter.
teclas 'Dracula' .6; teclas '<CR>' .8; es "y se elige de la lista" "$(ver 'g:colors_name')" "dracula"
# Después se puede seguir escribiendo.
es "y vuelve a escribir" "$(ver 'mode()')" "i"
# Tab termina de escribir el comando.
teclas '<C-k>'; teclas '/idi<Tab>'; es "Tab completa el comando" "$(ver 'getcmdline()')" "/idioma"
# Y también la opción. Enter lo ejecuta: cambia a chino.
teclas ' z<Tab>'; es "Tab completa la opción" "$(ver 'getcmdline()')" "/idioma zh"; teclas '<CR>' .6
# La ayuda está en chino ("guardar archivo").
teclas '<F1>'; es "/idioma zh: ayuda en chino" "$(ver 'search("保存文件","nw")>0')" "1"; teclas '<Esc>'
# Con un cambio, Ctrl+Q pregunta. "c" cancela también en chino.
teclas 'x<C-q>' .6; es "pregunta en chino: cancelar" "$(teclas c; vivo)" "si"
# Cambia a inglés y mira la ayuda.
comando '/language en'; teclas '<F1>'; es "/language en: ayuda en inglés" "$(ver 'search("Save the file","nw")>0')" "1"; teclas '<Esc>'
# Deshace el cambio, va al final, quita los iconos, guarda y sale.
teclas '<C-z><C-End>'; comando '/icons'; comando '/save'; comando '/exit' 1; es "/exit sigue funcionando" "$(vivo)" "no"
# Vuelve a abrir, para ver si se acuerda de todo:
abrir pos.py
# el tema,
es "recuerda el tema" "$(ver 'g:colors_name')" "dracula"
# el idioma,
es "recuerda el idioma" "$(lua 'require("code-t.ajustes").idioma')" "en"
# los iconos (el plugin no está cargado)
es "recuerda quitar los iconos" "$(lua 'package.loaded["nvim-web-devicons"] == nil')" "true"
# y la línea.
es "recuerda la línea" "$(ver 'line(".")')" "3"
# Cierra la única pestaña: queda un archivo sin nombre.
comando '/close' 1; es "/close cierra la pestaña" "$(ver 'expand("%:t")')" ""
# Sale.
comando '/exit' 1

# Resumen. "exit 1" avisa a otros programas de que algo ha fallado.
echo; if ((fallos)); then echo "$fallos fallos"; exit 1; else echo "Todo bien"; fi
