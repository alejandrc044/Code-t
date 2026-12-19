#!/usr/bin/env bash
# Comprueba code-t enviándole teclas y mirando qué ha pasado. El arranque se
# prueba sin pantalla (headless); el resto, en un pseudoterminal, porque sin
# pantalla Neovim no espera la respuesta de las preguntas.
set -uo pipefail
dir="$(mktemp -d)"; s="$dir/s"; fallos=0; pid=''
code-t --version >/dev/null || exit 1
nvim="$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/code-t/conda-base")/envs/code-terminal/bin/nvim"
trap 'kill $pid 2>/dev/null; rm -rf "$dir"' EXIT
cd "$dir"

abrir() {
  rm -f "$s"
  if [[ "$1" == --headless ]]; then code-t --listen "$s" "$@" >"$dir/salida" 2>&1 & pid=$!
  else python3 -c 'import pty, sys; pty.spawn(sys.argv[1:])' code-t --listen "$s" "$@" </dev/null >/dev/null 2>&1 & pid=$!
  fi
  for _ in {1..50}; do [[ -S "$s" ]] && break; sleep .1; done; sleep 2
}
teclas() { "$nvim" --server "$s" --remote-send "$1"; sleep "${2:-.4}"; }
ver() { "$nvim" --server "$s" --remote-expr "$1" 2>&1; }
lua() { ver "luaeval('$1')"; }
es() { # es <qué se prueba> <obtenido> <esperado>
  if [[ "$2" == "$3" ]]; then echo "  ok     $1"
  else echo "  FALLO  $1: esperaba [$3], hay [$2]"; fallos=$((fallos+1)); fi
}
vivo() { [[ -S "$s" ]] && echo si || echo no; } # Neovim borra su socket al salir
texto() { ver 'join(getline(1,"$"),"|")'; }
vaciar() { teclas '<C-a><BS>'; }

echo "Arranque"
abrir --headless test.py
es "sin errores al cargar" "$(cat "$dir/salida")" ""
es "nvim del entorno conda" "$(ver 'v:progpath')" "$(readlink -f "$nvim")"
es "tema" "$(ver 'g:colors_name')" "vscode"
es "empieza escribiendo" "$(ver 'mode()')" "i"
teclas 'import os<CR>x = no_existe' 6
es "pyright conectado" "$(lua 'vim.lsp.get_clients({bufnr=0})[1].name')" "pyright"
es "pyright avisa del error" "$(lua '#vim.diagnostic.get(0) > 0')" "true"
es "Python del usuario" "$(lua 'vim.lsp.get_clients({bufnr=0})[1].settings.python.pythonPath')" "$(command -v python3 || command -v python)"
es "colores de sintaxis" "$(lua 'vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil')" "true"
teclas '<CR>os.getc' 2
es "menú de sugerencias" "$(lua 'require("blink.cmp").is_visible()')" "true"
teclas '<Tab>' 1
es "Tab acepta la sugerencia" "$(ver 'getline(".")=~"^os.getcwd"')" "1"

teclas '<C-k>'; teclas '/exit<CR>' 1; rm -f test.py

echo "Edición"
abrir test.py
vaciar; teclas 'uno dos tres' 1
teclas '<C-z>'; es "Ctrl+Z deshace por pasos" "$(texto)" "uno dos"
teclas '<C-y>'; es "Ctrl+Y rehace" "$(texto)" "uno dos tres"
vaciar; teclas 'abc'
teclas '<S-Left><S-Left>Z'; es "Shift+flechas y escribir sustituye" "$(texto)" "aZ"
es "sigue escribiendo" "$(ver 'mode()')" "i"
lua 'vim.fn.setreg("+", "pegado")' >/dev/null; antes="$(ver 'getreg("+")')"
if [[ "$antes" == pegado ]]; then
  vaciar; teclas '<C-v>'; es "Ctrl+V pega" "$(texto)" "pegado"
  vaciar; teclas 'hola mundo<S-Home><C-c><End> <C-v>'; es "Ctrl+C copia" "$(texto)" "hola mundo hola mundo"
  teclas '<C-a><C-x>'; es "Ctrl+X corta" "$(texto)" ""
  teclas '<C-v>'; es "y se puede pegar" "$(texto)" "hola mundo hola mundo"
  vaciar; teclas 'abc<S-Left><C-v>'; es "Ctrl+V sustituye la selección" "$(texto)" "abhola mundo hola mundo"
else echo "  --     portapapeles no disponible, sin probar"; fi
vaciar; teclas 'a = 1<CR>b = 2<C-a><C-/>'; es "Ctrl+/ comenta la selección" "$(texto)" "# a = 1|# b = 2"
teclas '<C-a><C-/>'; es "Ctrl+/ descomenta" "$(texto)" "a = 1|b = 2"
teclas '<C-a><Tab>'; es "Tab sangra" "$(texto)" "    a = 1|    b = 2"
teclas '<C-a><S-Tab>'; es "Shift+Tab quita sangría" "$(texto)" "a = 1|b = 2"
vaciar; teclas 'x.y x.y xzy<C-h>x.y<CR>&/b<CR>a' 1; es "Ctrl+H reemplaza texto literal" "$(texto)" "&/b &/b xzy"
vaciar; teclas 'pan sal pan<Home><C-d>' .8; teclas '<C-d>' .8; for l in m i e l; do teclas $l .15; done; sleep .4; teclas '<Esc>' .6; teclas '<Esc>' .6
es "Ctrl+D cambia varias a la vez" "$(texto)" "miel sal miel"
es "y vuelve a escribir" "$(ver 'mode()')" "i"

echo "Guardar y barra de comandos"
vaciar; teclas '# /exit'
es "/exit en el código no sale" "$(vivo)" "si"
teclas '<C-s>'; es "Ctrl+S guarda" "$(cat test.py)" "# /exit"
teclas '<CR>fin'; teclas '<C-k>'; teclas '/save<CR>'; es "/save guarda" "$(tail -1 test.py | grep -c fin)" "1"
lua 'vim.fn.setreg("/", "")' >/dev/null
teclas '<Esc>'; teclas '/nada<CR>'; es "comando desconocido no sale" "$(vivo)" "si"
es "no se lanza ninguna búsqueda" "$(ver 'getreg("/")')" ""
teclas '<F1>'; es "F1 muestra /exit" "$(ver 'search("/exit","nw")>0')" "1"
teclas '<Esc>'; es "Esc cierra la ayuda" "$(ver 'expand("%:t")')" "test.py"
teclas 'cambio<C-k>'; teclas '/exit<CR>'; teclas 'c'; es "/exit con cambios: Cancelar" "$(vivo)" "si"
teclas '<Esc>'; teclas '/exit<CR>'; teclas 's' 1; es "/exit con cambios: Salir sin guardar" "$(vivo)" "no"
es "y no los guarda" "$(grep -c cambio test.py)" "0"
abrir test.py; teclas 'G1<C-k>'; teclas '/exit<CR>'; teclas 'g' 1; es "/exit con cambios: Guardar" "$(vivo)$(grep -c G1 test.py)" "no1"
abrir test.py; teclas '<Esc>'; teclas '/exit<CR>' 1; es "/exit sin cambios cierra" "$(vivo)" "no"

echo "Paneles"
mkdir -p carpeta; echo 1 > carpeta/a.txt; echo 2 > carpeta/b.txt
abrir carpeta/
es "carpeta: explorador abierto" "$(lua '#vim.tbl_filter(function(w) return vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" end, vim.api.nvim_list_wins())')" "1"
es "carpeta: es la actual" "$(ver 'fnamemodify(getcwd(),":t")')" "carpeta"
teclas '<C-b>' .8; es "Ctrl+B lo cierra" "$(ver 'winnr("$")')" "1"
ver 'execute("edit a.txt | edit b.txt")' >/dev/null; sleep 1; teclas '<C-PageDown>'; es "cambia de pestaña" "$(ver 'expand("%:t")')" "a.txt"
teclas '<C-w>'; es "Ctrl+W cierra la pestaña" "$(ver 'expand("%:t")')" "b.txt"
teclas '<C-ñ>' 1; es "terminal integrada" "$(ver '&buftype')" "terminal"
teclas '<C-ñ>' .8; es "y se cierra" "$(ver 'expand("%:t")')" "b.txt"
teclas '<C-p>' 1; es "Ctrl+P buscador" "$(ver '&filetype')" "TelescopePrompt"
teclas '<Esc>'; es "Esc lo cierra" "$(ver 'expand("%:t")')" "b.txt"
teclas '<C-q>' 1; es "Ctrl+Q sale" "$(vivo)" "no"

echo; if ((fallos)); then echo "$fallos fallos"; exit 1; else echo "Todo bien"; fi
