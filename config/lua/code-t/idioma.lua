-- Idiomas. Los textos se escriben en español en el código con T('texto') y aquí
-- están sus traducciones. Si falta una, se ve el texto en español.
-- Para añadir un idioma: una fila en M.lista, su locale y su tabla en M.textos.
-- Las preferencias guardadas: de aquí sale el idioma elegido.
local ajustes = require('code-t.ajustes')
-- Lo que este archivo ofrece a los demás.
local M = {}

-- Idiomas disponibles: { código, texto que se ve en la lista }.
M.lista = { { 'es', 'Español' }, { 'en', 'English (inglés)' }, { 'zh', '中文 (chino)' } }

-- Nombre de cada idioma en Linux: idioma, país y codificación.
local locales = { es = 'es_ES.UTF-8', en = 'en_US.UTF-8', zh = 'zh_CN.UTF-8' }

-- LAS TRADUCCIONES. En cada línea: ['texto en español'] = 'traducción'.
-- El español de la izquierda tiene que ser idéntico al del código.
-- Símbolos especiales:
--   %s y %d   un hueco donde se pone un nombre (%s) o un número (%d)
--   \n        salto de línea
--   &         la letra siguiente es la que se pulsa para elegir esa opción
M.textos = {
  -- Inglés
  en = {
    -- Barra de comandos
    ['Comando (/help: ver todos, Tab: completar): '] = 'Command (/help: see all, Tab: complete): ',
    ['No existe "/%s". Escribe /help para ver los comandos.'] = 'There is no "/%s". Type /help to see the commands.',
    ['Salir de code-t'] = 'Quit code-t',
    ['Guardar el archivo'] = 'Save the file',
    ['Mostrar los atajos'] = 'Show the shortcuts',
    ['Cerrar la pestaña'] = 'Close the tab',
    ['Cambiar los colores'] = 'Change the colors',
    ['Cambiar el idioma'] = 'Change the language',
    ['Activar o quitar los iconos'] = 'Turn icons on or off',
    ['Vuelve a abrir code-t para ver el cambio.'] = 'Reopen code-t to see the change.',
    ['Elige un tema'] = 'Choose a theme',
    ['Elige un idioma'] = 'Choose a language',
    -- Temas
    ['VSCode oscuro'] = 'VSCode dark',
    ['VSCode claro'] = 'VSCode light',
    ['Konsole (los colores de tu terminal)'] = 'Konsole (your terminal colors)',
    ['No encuentro los colores de Konsole: uso los de VSCode con fondo transparente.'] =
      'Konsole colors not found: using VSCode colors with a transparent background.',
    -- Archivos
    ['Guardar como: '] = 'Save as: ',
    ['No se ha guardado: '] = 'Not saved: ',
    ['Hay cambios sin guardar:'] = 'There are unsaved changes:',
    ['(sin nombre)'] = '(no name)',
    ['Este archivo tiene cambios sin guardar.'] = 'This file has unsaved changes.',
    ['&Guardar y salir\nSalir &sin guardar\n&Cancelar'] = '&Save and quit\n&Quit without saving\n&Cancel',
    ['&Guardar y cerrar\nCerrar &sin guardar\n&Cancelar'] = '&Save and close\nClose &without saving\n&Cancel',
    -- Buscar
    ['Buscar en este archivo'] = 'Find in this file',
    ['Abrir archivo'] = 'Open file',
    ['Buscar en todo el proyecto'] = 'Find in the whole project',
    ['Buscar: '] = 'Find: ',
    ['Reemplazar por: '] = 'Replace with: ',
    ['No se ha encontrado: '] = 'Not found: ',
    ['%d sitios: escribe el texto nuevo y pulsa Esc para aplicarlo'] = '%d places: type the new text and press Esc to apply it',
    -- Pantalla
    ['Salir: Esc y /exit  |  Ayuda: F1'] = 'Quit: Esc and /exit  |  Help: F1',
    ['EXPLORADOR'] = 'EXPLORER',
    -- Ayuda
    [' Atajos de code-t '] = ' code-t shortcuts ',
    [' Flechas: ver más  |  Esc: cerrar '] = ' Arrows: see more  |  Esc: close ',
    ['Comandos (pulsa Esc, escribe y Enter)'] = 'Commands (press Esc, type, Enter)',
    ['Si tu terminal se queda con un atajo, usa la otra forma.'] = 'If your terminal keeps a shortcut for itself, use the other one.',
    ['Archivos'] = 'Files', ['Editar'] = 'Edit', ['Buscar'] = 'Find', ['Código'] = 'Code',
    ['Paneles'] = 'Panels', ['Escribir'] = 'Typing', ['Explorador'] = 'Explorer',
    ['Guardar'] = 'Save', ['Cerrar pestaña'] = 'Close tab', ['Salir'] = 'Quit',
    ['Deshacer'] = 'Undo', ['Rehacer'] = 'Redo',
    ['Copiar (sin selección: la línea)'] = 'Copy (nothing selected: the line)',
    ['Cortar (sin selección: la línea)'] = 'Cut (nothing selected: the line)',
    ['Pegar'] = 'Paste', ['Seleccionar todo'] = 'Select all', ['Comentar línea'] = 'Comment line',
    ['Elegir la siguiente igual (Esc aplica)'] = 'Pick the next match (Esc applies)',
    ['Reemplazar'] = 'Replace', ['Ir a la definición'] = 'Go to definition',
    ['Renombrar símbolo'] = 'Rename symbol', ['Acciones rápidas'] = 'Quick actions',
    ['Ver documentación'] = 'Show documentation',
    ['Explorador de archivos'] = 'File explorer', ['Terminal integrada'] = 'Built-in terminal',
    ['Pestaña siguiente'] = 'Next tab', ['Pestaña anterior'] = 'Previous tab',
    ['Barra de comandos'] = 'Command bar', ['Esta ayuda'] = 'This help',
    ['Shift+flechas'] = 'Shift+arrows', ['Seleccionar texto'] = 'Select text',
    ['Sangrar / quitar sangría'] = 'Indent / unindent',
    ['Tab o Enter (menú abierto)'] = 'Tab or Enter (menu open)', ['Aceptar sugerencia'] = 'Accept suggestion',
    ['Ctrl+Espacio'] = 'Ctrl+Space', ['Pedir sugerencias'] = 'Ask for suggestions',
    ['Enter o clic'] = 'Enter or click', ['Abrir'] = 'Open',
    ['Retroceso'] = 'Backspace', ['Ir a la carpeta de arriba'] = 'Go to the parent folder',
    ['Selector de archivos'] = 'File picker',
    ['Crear / renombrar / borrar'] = 'Create / rename / delete',
  },
  -- Chino simplificado, con los textos en el mismo orden que el inglés.
  zh = {
    ['Comando (/help: ver todos, Tab: completar): '] = '命令（/help：查看全部，Tab：补全）：',
    ['No existe "/%s". Escribe /help para ver los comandos.'] = '没有“/%s”命令。输入 /help 查看所有命令。',
    ['Salir de code-t'] = '退出 code-t',
    ['Guardar el archivo'] = '保存文件',
    ['Mostrar los atajos'] = '显示快捷键',
    ['Cerrar la pestaña'] = '关闭标签页',
    ['Cambiar los colores'] = '更换颜色主题',
    ['Cambiar el idioma'] = '切换语言',
    ['Activar o quitar los iconos'] = '开启或关闭图标',
    ['Vuelve a abrir code-t para ver el cambio.'] = '重新打开 code-t 后生效。',
    ['Elige un tema'] = '选择主题',
    ['Elige un idioma'] = '选择语言',
    ['VSCode oscuro'] = 'VSCode 深色',
    ['VSCode claro'] = 'VSCode 浅色',
    ['Konsole (los colores de tu terminal)'] = 'Konsole（使用终端的颜色）',
    ['No encuentro los colores de Konsole: uso los de VSCode con fondo transparente.'] =
      '找不到 Konsole 的颜色：使用 VSCode 颜色和透明背景。',
    ['Guardar como: '] = '另存为：',
    ['No se ha guardado: '] = '未保存：',
    ['Hay cambios sin guardar:'] = '有未保存的更改：',
    ['(sin nombre)'] = '（未命名）',
    ['Este archivo tiene cambios sin guardar.'] = '此文件有未保存的更改。',
    ['&Guardar y salir\nSalir &sin guardar\n&Cancelar'] = '保存并退出(&S)\n不保存退出(&Q)\n取消(&C)',
    ['&Guardar y cerrar\nCerrar &sin guardar\n&Cancelar'] = '保存并关闭(&S)\n不保存关闭(&W)\n取消(&C)',
    ['Buscar en este archivo'] = '在此文件中查找',
    ['Abrir archivo'] = '打开文件',
    ['Buscar en todo el proyecto'] = '在整个项目中查找',
    ['Buscar: '] = '查找：',
    ['Reemplazar por: '] = '替换为：',
    ['No se ha encontrado: '] = '未找到：',
    ['%d sitios: escribe el texto nuevo y pulsa Esc para aplicarlo'] = '%d 处：输入新文本，按 Esc 应用',
    ['Salir: Esc y /exit  |  Ayuda: F1'] = '退出：Esc 然后 /exit  |  帮助：F1',
    ['EXPLORADOR'] = '资源管理器',
    [' Atajos de code-t '] = ' code-t 快捷键 ',
    [' Flechas: ver más  |  Esc: cerrar '] = ' 方向键：查看更多  |  Esc：关闭 ',
    ['Comandos (pulsa Esc, escribe y Enter)'] = '命令（按 Esc，输入后按 Enter）',
    ['Si tu terminal se queda con un atajo, usa la otra forma.'] = '如果终端占用了某个快捷键，请使用另一个。',
    ['Archivos'] = '文件', ['Editar'] = '编辑', ['Buscar'] = '查找', ['Código'] = '代码',
    ['Paneles'] = '面板', ['Escribir'] = '输入', ['Explorador'] = '资源管理器',
    ['Guardar'] = '保存', ['Cerrar pestaña'] = '关闭标签页', ['Salir'] = '退出',
    ['Deshacer'] = '撤销', ['Rehacer'] = '重做',
    ['Copiar (sin selección: la línea)'] = '复制（未选择时复制整行）',
    ['Cortar (sin selección: la línea)'] = '剪切（未选择时剪切整行）',
    ['Pegar'] = '粘贴', ['Seleccionar todo'] = '全选', ['Comentar línea'] = '注释行',
    ['Elegir la siguiente igual (Esc aplica)'] = '选择下一个相同项（Esc 应用）',
    ['Reemplazar'] = '替换', ['Ir a la definición'] = '转到定义',
    ['Renombrar símbolo'] = '重命名符号', ['Acciones rápidas'] = '快速操作',
    ['Ver documentación'] = '查看文档',
    ['Explorador de archivos'] = '文件资源管理器', ['Terminal integrada'] = '内置终端',
    ['Pestaña siguiente'] = '下一个标签页', ['Pestaña anterior'] = '上一个标签页',
    ['Barra de comandos'] = '命令栏', ['Esta ayuda'] = '本帮助',
    ['Shift+flechas'] = 'Shift+方向键', ['Seleccionar texto'] = '选择文本',
    ['Sangrar / quitar sangría'] = '增加 / 减少缩进',
    ['Tab o Enter (menú abierto)'] = 'Tab 或 Enter（菜单打开时）', ['Aceptar sugerencia'] = '接受建议',
    ['Ctrl+Espacio'] = 'Ctrl+空格', ['Pedir sugerencias'] = '请求建议',
    ['Enter o clic'] = 'Enter 或单击', ['Abrir'] = '打开',
    ['Retroceso'] = '退格键', ['Ir a la carpeta de arriba'] = '转到上级文件夹',
    ['Selector de archivos'] = '文件选择器',
    ['Crear / renombrar / borrar'] = '新建 / 重命名 / 删除',
  },
}

-- Traduce un texto. Con más argumentos, los coloca en %s, %d...
-- Los "..." recogen los datos que haya detrás del texto, si los hay.
function M.T(texto, ...)
  -- Busca el idioma, dentro el texto y, si algo falta, se queda con el original.
  local t = (M.textos[ajustes.idioma] or {})[texto] or texto
  -- Con datos detrás, rellena los huecos. Sin datos, devuelve el texto tal cual.
  return select('#', ...) > 0 and t:format(...) or t
end

-- Idioma de los mensajes propios de Neovim (si el sistema lo tiene instalado).
-- Se llama al arrancar y al cambiar de idioma.
function M.aplicar()
  -- Solo si se conoce el nombre de ese idioma en Linux.
  if locales[ajustes.idioma] then
    -- "language messages" cambia el idioma de los mensajes. pcall: si el sistema no
    -- lo tiene, se quedan como estaban.
    pcall(vim.cmd, 'silent language messages ' .. locales[ajustes.idioma])
  end
end

-- Cambia de idioma. Es lo que hace el comando /idioma.
function M.cambiar(codigo)
  -- Al asignarlo, ajustes.lua lo guarda en el disco.
  ajustes.idioma = codigo
  -- Cambia los mensajes de Neovim.
  M.aplicar()
  -- Vuelve a pintar la barra de estado.
  require('lualine').refresh()
  -- Vuelve a pintar las pestañas, donde está el título del explorador.
  vim.cmd('redrawtabline')
end

return M
