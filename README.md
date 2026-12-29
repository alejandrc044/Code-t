# Code-t

Editor de código para la terminal que se usa como VSCode: escribes directamente,
con colores, sugerencias, avisos de errores, pestañas, explorador de archivos y
terminal integrada.

## Instalación rápida

Necesitas Linux (procesador x86_64 o ARM) y conda ([Miniconda](https://docs.conda.io/projects/miniconda/) o [Miniforge](https://github.com/conda-forge/miniforge)).

```bash
git clone https://github.com/alejandrc044/Code-t.git
cd Code-t
./install.sh
```

Después abre un archivo o una carpeta con `code-t archivo.py`. Pulsa **F1** para
ver los atajos. Para salir, pulsa **Esc** y escribe `/exit`.

Para ponerlo al día más adelante, ejecuta `./update.sh` en la misma carpeta.

> Si no tienes `wl-clipboard` ni `xclip` (para copiar y pegar), `install.sh`
> ofrece instalarlo con el gestor de tu distribución (`apt`, `dnf`, `pacman` o
> `zypper`). También se ofrece a añadir `code-t` al PATH si hace falta.

## Índice

1. [Qué es](#1-qué-es)
2. [Las piezas](#2-las-piezas)
3. [Qué pasa cuando escribes "code-t"](#3-qué-pasa-cuando-escribes-code-t)
4. [Cómo está organizado el proyecto](#4-cómo-está-organizado-el-proyecto)
5. [Los archivos de configuración, uno a uno](#5-los-archivos-de-configuración-uno-a-uno)
6. [Dónde se guarda cada cosa en tu PC](#6-dónde-se-guarda-cada-cosa-en-tu-pc)
7. [Cómo funciona por dentro](#7-cómo-funciona-por-dentro)
8. [Los plugins y para qué sirve cada uno](#8-los-plugins-y-para-qué-sirve-cada-uno)
9. [Instalar, actualizar y desinstalar](#9-instalar-actualizar-y-desinstalar)
10. [Las pruebas](#10-las-pruebas)
11. [Cómo cambiar cosas](#11-cómo-cambiar-cosas)
12. [Límites conocidos](#12-límites-conocidos)
13. [Si algo falla](#13-si-algo-falla)
14. [Palabras técnicas](#14-palabras-técnicas)

## 1. Qué es

code-t es un editor de código que se abre dentro de la terminal y se usa como
VSCode: escribes directamente, con colores, sugerencias, avisos de errores,
pestañas, explorador de archivos y terminal integrada.

No es un editor hecho desde cero. Es Neovim (un editor de terminal muy potente)
con una configuración propia que le quita la forma de uso de Vim y le pone la de
VSCode. Esa configuración es lo que hay en este proyecto.

## 2. Las piezas

```
Tu terminal (Konsole)
   |
   v
Comando code-t ............ un script pequeño que lo prepara todo
   |
   v
Neovim .................... el editor (dentro del entorno conda)
   |
   +-- Configuración ...... los archivos .lua de este proyecto
   +-- Plugins ............ piezas hechas por otros: explorador, pestañas...
   +-- Servidores ......... programas aparte que entienden cada lenguaje
```

Las sugerencias y los errores no los calcula el editor. Los calculan los
servidores de lenguaje, programas que se ejecutan al lado y le van contestando.
Varios son los mismos que usa VSCode.

## 3. Qué pasa cuando escribes "code-t"

Primero trabaja el script (`bin/code-t`):

1. Busca el entorno conda `code-terminal`. La primera vez pregunta a conda
   (`conda info --base`), que tarda cerca de un segundo, y apunta la respuesta
   para las siguientes. Si tienes varios conda, elige el que tiene el entorno.
2. Apunta tu PATH y tu Python de ese momento, antes de cambiar nada.
3. Pone los programas del entorno los primeros del PATH. Solo afecta a code-t,
   no a tu terminal.
4. Define `NVIM_APPNAME=code-t`. Esto le dice a Neovim que use la carpeta
   `~/.config/code-t` y no `~/.config/nvim`.
5. Arranca Neovim con lo que hayas escrito detrás de `code-t`.

Después, Neovim lee `config/init.lua`, que carga las partes en este orden:

```
opciones -> plugins -> tema -> idioma -> modo sin Vim -> atajos
         -> lenguajes -> qué abrir
```

Y al final se abre lo que has pedido:

| Orden | Qué abre |
|---|---|
| `code-t archivo.py` | ese archivo. Si no existe, se crea al guardar. |
| `code-t carpeta/` | entra en la carpeta y muestra el explorador. |
| `code-t` | lo mismo, con la carpeta en la que estás. |

## 4. Cómo está organizado el proyecto

```
Code-t/
|-- README.md              este documento
|-- install.sh             instala code-t
|-- update.sh              lo pone al día (código, programas, plugins, servidores)
|-- uninstall.sh           lo quita
|-- bin/
|   `-- code-t             el comando
|-- config/                la configuración (se copia a ~/.config/code-t)
|   |-- init.lua           punto de entrada
|   |-- lazy-lock.json     versión exacta de cada plugin
|   `-- lua/code-t/
|       |-- opciones.lua
|       |-- lazy.lua
|       |-- ajustes.lua
|       |-- temas.lua
|       |-- idioma.lua
|       |-- no_modal.lua
|       |-- acciones.lua
|       |-- atajos.lua
|       |-- comandos.lua
|       |-- ayuda.lua
|       |-- lenguajes.lua
|       |-- inicio.lua
|       `-- plugins/
|           |-- interfaz.lua
|           `-- editor.lua
`-- tests/
    |-- prueba.sh          prueba automática de todo
    `-- traducciones.lua   avisa si falta algún texto por traducir
```

El código está comentado línea a línea. Para leerlo, empieza por las guías
rápidas que hay al principio de `config/init.lua` (Lua) y de `bin/code-t` (Bash).
`lazy-lock.json` no lleva comentarios porque ese formato no los permite.

> **Importante:** el editor no lee la carpeta `config/` del proyecto, sino su
> copia en `~/.config/code-t`. Cambia siempre la del proyecto y ejecuta
> `./install.sh`.

## 5. Los archivos de configuración, uno a uno

| Archivo | Qué hace |
|---|---|
| `init.lua` | Solo carga los demás en orden. |
| `opciones.lua` | Opciones generales: números de línea, sangría de 4 espacios, ratón, selección con Shift+flechas, una sola barra de estado. |
| `lazy.lua` | Pone en marcha lazy.nvim, el gestor de plugins, y lo descarga si falta. |
| `ajustes.lua` | Guarda y lee tus preferencias: tema, idioma e iconos. |
| `temas.lua` | La lista de temas y cómo se aplica cada uno, incluido el de Konsole. |
| `idioma.lua` | Las traducciones al inglés y al chino. |
| `no_modal.lua` | Hace que siempre estés escribiendo, sin los modos de Vim. |
| `acciones.lua` | Lo que el editor sabe hacer: guardar, salir, copiar, buscar, comentar... Es el archivo principal. No decide con qué tecla se hace cada cosa. |
| `atajos.lua` | Une cada tecla con una acción. |
| `comandos.lua` | Une cada comando "/" con una acción, y contiene la barra donde se escriben. |
| `ayuda.lua` | La ventana de F1. Los atajos y comandos los saca de los dos archivos anteriores, así que se actualiza sola al añadir uno. |
| `lenguajes.lua` | Qué lenguajes hay, cómo se instalan y actualizan sus servidores y cómo se ven los errores. |
| `inicio.lua` | Decide si se abre un archivo o una carpeta, y recuerda la última línea. |
| `plugins/interfaz.lua` | Los plugins que se ven: temas, pestañas, barra, explorador, terminal, git. |
| `plugins/editor.lua` | Los plugins que ayudan a escribir: sugerencias, buscador, colores, cursores. |

Cómo se relacionan los más importantes:

```
     atajos.lua ----.
                    +----> acciones.lua ----> Neovim y plugins
     comandos.lua --'
          |
          +--------------> temas.lua, idioma.lua ----> ajustes.lua
     ayuda.lua  (lee las listas de atajos.lua y comandos.lua)
```

## 6. Dónde se guarda cada cosa en tu PC

| Carpeta | Qué hay |
|---|---|
| `~/.local/bin/code-t` | el comando |
| `~/.config/code-t/` | la configuración que se usa |
| `~/.local/share/code-t/` | plugins, servidores y colores de sintaxis |
| `~/.local/state/code-t/` | tus preferencias (`ajustes.json`), la última posición en cada archivo, registros y copias de recuperación (carpeta swap) |
| `~/.cache/code-t/` | datos temporales y dónde está conda |
| `(conda)/envs/code-terminal/` | Neovim, Node, git, ripgrep, fd, compilador, Python, Go, Java y clangd |

Tu configuración normal de Neovim (`~/.config/nvim`), si algún día la tienes, no
se toca: son carpetas distintas.

## 7. Cómo funciona por dentro

### 7.1 Escribir sin saber Vim

Vim tiene "modos": en uno escribes y en otro las letras son órdenes. code-t
vigila el modo. Si estás en un archivo y Neovim pasa al modo de órdenes, lo
devuelve enseguida al de escribir. En el explorador hace lo contrario, porque
ahí no se escribe: las teclas mueven y abren.

### 7.2 Atajos

Cada atajo tiene dos formas, con Shift y sin Shift, porque muchos terminales
envían lo mismo para las dos o se quedan con una. Los que algunos terminales
no envían, como Ctrl+ñ, tienen además otra con Alt.

Dentro de la terminal integrada, Ctrl+letra va a la terminal. Así Ctrl+C sigue
parando programas.

**Ctrl+Tab** o **Alt+A** abre en el centro de la pantalla el selector de
archivos: las carpetas y sus archivos. Te mueves con las flechas o el ratón,
Enter o un clic abre, Retroceso sube a la carpeta de arriba, y Esc o la misma
tecla lo cierran.

### 7.3 Barra de comandos

Con Esc o Ctrl+K aparece una línea abajo que solo lee texto. Al pulsar Enter,
code-t busca ese nombre en su lista y hace la acción. Por eso nunca lanza una
búsqueda, y escribir `/exit` dentro de tu código no cierra nada.

Esc cierra primero lo que haya abierto (sugerencias o selección). Ctrl+K abre
la barra siempre.

Con `/tema` o `/idioma` puedes poner la opción detrás (`/tema dracula`) o dejar
que te enseñe la lista.

### 7.4 Guardar y salir

Al salir se miran todos los archivos abiertos. Si alguno tiene cambios,
pregunta: guardar y salir, salir sin guardar o cancelar. Si eliges guardar y
uno falla, no se cierra, para que no pierdas nada.

Además, Neovim mantiene una copia de recuperación de lo que editas. Si se va la
luz, al volver a abrir el archivo te ofrecerá recuperarlo.

### 7.5 Deshacer

Vim deshace de golpe todo lo escrito seguido. code-t pone un corte en cada
espacio y cada Enter, y así Ctrl+Z va palabra a palabra.

### 7.6 Copiar y pegar

Usa el portapapeles del sistema mediante wl-clipboard o xclip. Sin nada
seleccionado, copiar y cortar actúan sobre la línea entera, como en VSCode.

### 7.7 Colores del código

Los pone treesitter, que entiende la estructura del código en vez de buscar
palabras sueltas. Necesita un "analizador" por lenguaje, que se compila al
instalar; para eso hace falta el compilador.

### 7.8 Errores y sugerencias

Al abrir un archivo arranca el servidor de su lenguaje:

| Lenguaje | Servidor |
|---|---|
| Python | pyright |
| JavaScript/TS | typescript-language-server |
| HTML, CSS, JSON | vscode-langservers-extracted |
| Bash | bash-language-server |
| Lua | lua-language-server |
| Go | gopls |
| C y C++ | clangd |
| PHP | intelephense |
| Java | jdtls |
| Rust | rust-analyzer (necesita que instales Rust) |

El servidor lee tu código y envía los errores, que se ven subrayados y con un
punto a la izquierda. El mensaje aparece al dejar quieto el cursor o el ratón
encima.

Las sugerencias las muestra blink.cmp, que junta lo que dice el servidor con
plantillas de código, rutas de archivos y palabras del archivo. Dentro de un
comentario no sugiere nada.

### 7.9 El Python de tus proyectos

code-t usa el Python que tengas activo al abrirlo, no el suyo. Si tu proyecto
usa otro entorno conda, actívalo antes:

```bash
conda activate mi-entorno
code-t mi-proyecto/
```

Si no, marcará como error librerías que sí tienes en ese entorno. La terminal
integrada también usa tu PATH de siempre.

### 7.10 Temas

Al cambiar de tema se aplica y se apunta en `ajustes.json`.

El tema "konsole" mira cuál es tu perfil por defecto de Konsole, lee su archivo
de colores y los reparte: un color para las palabras clave, otro para los
textos, etc. No pinta el fondo, y por eso se ve el de tu terminal, con su
transparencia. Si no encuentra los colores, avisa y usa los de VSCode.

### 7.11 Idiomas

Los textos están en español en el código, y cada uno pasa por una función, `T()`,
que busca su traducción. Si falta, se ve en español. También se cambia el
idioma de los mensajes de Neovim. Algunos textos de los plugins siguen en
inglés.

### 7.12 Iconos

Los iconos son letras especiales de una "Nerd Font". Aunque tu fuente no los
tenga, el sistema suele tomarlos de otra que sí. Si aun así se ven mal,
`/iconos` los cambia por letras normales al volver a abrir code-t.

## 8. Los plugins y para qué sirve cada uno

| Plugin | Para qué |
|---|---|
| lazy.nvim | instala y carga los demás |
| vscode, dracula, catppuccin | temas |
| bufferline.nvim | pestañas de arriba |
| lualine.nvim | barra de estado |
| neo-tree.nvim | explorador de archivos y selector de Ctrl+Tab |
| toggleterm.nvim | terminal integrada |
| gitsigns.nvim | marcas de git en el margen |
| indent-blankline.nvim | líneas de sangría |
| nvim-web-devicons | iconos |
| nvim-treesitter | colores del código |
| nvim-lspconfig | cómo arrancar cada servidor de lenguaje |
| mason.nvim | descarga los servidores |
| blink.cmp | menú de sugerencias |
| friendly-snippets | plantillas de código |
| telescope.nvim | buscador de archivos y texto |
| telescope-ui-select | menús para elegir (temas, acciones rápidas...) |
| nvim-autopairs | cierra paréntesis y comillas |
| multicursor.nvim | Ctrl+D, cambiar varias palabras a la vez |
| plenary.nvim, nui.nvim | piezas que necesitan otros plugins |

La versión de cada uno está fijada en `lazy-lock.json`. Así, reinstalar da siempre
el mismo resultado y no se rompe porque un plugin haya cambiado.

## 9. Instalar, actualizar y desinstalar

`./install.sh` se puede ejecutar las veces que quieras. Hace cinco pasos:

1. Crea el entorno conda `code-terminal`, o lo reutiliza, e instala lo que
   necesita desde conda-forge.
2. Comprueba el portapapeles. Solo si falta, pregunta antes de usar sudo
   para instalarlo con el gestor de tu distribución.
3. Copia `config/` a `~/.config/code-t`. Si la que había es distinta, la guarda
   antes como `~/.config/code-t.copia-FECHA`.
4. Copia el comando a `~/.local/bin`.
5. Descarga plugins, servidores y colores. Si algo falla, lo dice y se para.

Al final, si no tienes ninguna Nerd Font, se ofrece a instalar una.

`./update.sh` pone code-t al día. Solo usa Bash y conda (nunca dnf, apt ni sudo),
así que funciona igual en cualquier distribución de Linux. Hace cinco pasos:

1. Baja los cambios de este repositorio de GitHub (`git pull`). Si tienes
   cambios propios que chocan, avisa y sigue con lo demás.
2. Actualiza los programas del entorno conda, desde conda-forge.
3. Ejecuta `install.sh`, que instala lo que la versión nueva necesite por
   primera vez (programas de conda, configuración, comando, plugins, servidores).
4. Actualiza los plugins y copia el nuevo `config/lazy-lock.json` al proyecto.
5. Actualiza servidores de lenguaje y colores. Si algo falla, se para.

Si tras actualizar algo va mal, vuelve a las versiones de antes con:

```bash
git checkout config/lazy-lock.json && ./install.sh
```

`./uninstall.sh` pregunta y borra todo lo de code-t del [apartado 6](#6-dónde-se-guarda-cada-cosa-en-tu-pc),
incluidas tus preferencias. El entorno conda solo lo borra si dices que sí a una
segunda pregunta. No borra las copias `~/.config/code-t.copia-FECHA` ni esta carpeta.

## 10. Las pruebas

```bash
./tests/prueba.sh
```

Abre code-t de verdad en una carpeta temporal, le envía teclas y mira el
resultado: que conecta pyright, que se copia y se pega, que `/exit` pregunta, que
cambian los temas, etc. Termina con "Todo bien" o con la lista de fallos. No
cambia tus preferencias, pero sí usa el portapapeles.

Prueba la versión instalada: ejecuta antes `./install.sh` si has cambiado algo.

## 11. Cómo cambiar cosas

Edita el archivo del proyecto y después ejecuta `./install.sh`.

| Quiero... | Archivo (dentro de `config/lua/code-t/`) |
|---|---|
| añadir un lenguaje | `lenguajes.lua`, una línea en cada lista |
| cambiar un atajo | `atajos.lua`, cambia la tecla en su fila |
| añadir un comando "/" | `comandos.lua`, una fila más |
| añadir un tema | `plugins/interfaz.lua` (el plugin) y `temas.lua` |
| ajustar el tema Konsole | `temas.lua`, función `konsole()` |
| añadir un idioma | `idioma.lua` |
| cambiar la sangría | `opciones.lua`, `shiftwidth` y `tabstop` |

Ejemplo. Para crear `/version`, añade esta fila a la lista de `comandos.lua`:

```lua
{ es = 'version', en = 'version', 'Ver la versión de Neovim', function()
  vim.notify(tostring(vim.version()))
end },
```

Aparecerá en F1 sin hacer nada más. Si quieres la descripción en otros idiomas,
añádela también en `idioma.lua`.

## 12. Límites conocidos

- Konsole se queda por defecto con varias combinaciones Ctrl+Shift, como copiar,
  pegar o cerrar la pestaña. En esos casos usa la forma sin Shift.
- herdr usa Ctrl+B como tecla propia. Para el explorador, usa Alt+B.
- Alt+Tab no llega a code-t: KDE la usa para cambiar de ventana. Ctrl+Tab
  tampoco llega en Konsole, que la usa para volver a su última pestaña. Por eso
  el selector de archivos (la ventana del centro) va también con Alt+A, y cambiar
  de pestaña con Ctrl+RePág / Ctrl+AvPág.
- Ctrl+D aplica el cambio en los demás sitios al pulsar Esc, no mientras
  escribes. Si pegas texto justo después de Ctrl+D se puede perder.
- Rust solo tiene colores hasta que instales Rust (cargo).
- No se recuerda la última línea de los archivos que están en `/tmp`.
- Quitar o poner los iconos necesita volver a abrir code-t.

## 13. Si algo falla

**"no encuentro el entorno conda code-terminal"**
Ejecuta `./install.sh`.

**Un atajo no hace nada**
Mira en F1 si tiene otra forma. Seguramente se lo queda el terminal.

**No hay errores ni sugerencias en un lenguaje**
El registro está en `~/.local/state/code-t/logs/lsp.log`.

**Marca como error una librería que tienes instalada**
Activa su entorno antes de abrir code-t ([apartado 7.9](#79-el-python-de-tus-proyectos)).

**Pregunta por un "archivo de intercambio" al abrir un archivo**
Ese archivo está abierto en otro code-t, o se cerró de golpe. Si se cerró
de golpe, elige recuperar.

**Quiero volver a las preferencias del principio**
Borra `~/.local/state/code-t/ajustes.json`.

**Quiero volver a la primera versión guardada**
Está en git con la etiqueta `code-t-v1`. Guarda antes tus cambios.

## 14. Palabras técnicas

| Palabra | Significado |
|---|---|
| Entorno conda | carpeta con programas aislados del resto del sistema |
| LSP | forma común en que un editor habla con los servidores de lenguaje |
| Lua | lenguaje en el que se escribe la configuración de Neovim |
| PATH | lista de carpetas donde la terminal busca los programas |
| Plugin | pieza que añade una función al editor |
| Sangría | los espacios al principio de una línea |
| Servidor | aquí, un programa de tu PC que entiende un lenguaje. No es nada de internet |
| Snippet | plantilla de código que se inserta entera |
