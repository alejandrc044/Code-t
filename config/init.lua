-- code-t: punto de entrada. Cada parte vive en su archivo dentro de lua/code-t/.
require('code-t.opciones')   -- aspecto y comportamiento general
require('code-t.lazy')       -- plugins (lista en lua/code-t/plugins/)
require('code-t.no_modal')   -- escribir directamente, sin los modos de Vim
require('code-t.atajos').activar()
require('code-t.lenguajes').activar()
require('code-t.inicio')     -- qué se abre según: archivo, carpeta o nada
