local opt = vim.opt

-- Busqueda y visualizacion.
opt.showmatch = true       -- Muestra brevemente el parentesis o corchete pareja.
opt.hlsearch = true        -- Resalta las coincidencias de la ultima busqueda.
opt.incsearch = true       -- Actualiza la busqueda mientras se escribe.
opt.number = true          -- Muestra numeros de linea.
opt.relativenumber = false -- Usa numeros absolutos, no relativos.
opt.cursorline = true      -- Resalta la linea donde esta el cursor. opt.colorcolumn = "80"

-- Indentacion personal de cuatro espacios.
opt.tabstop = 4      -- Ancho visual de un tabulador.
opt.softtabstop = 4  -- Espacios insertados o borrados al pulsar Tab/Backspace.
opt.shiftwidth = 4   -- Ancho usado por >>, << y la indentacion automatica.
opt.expandtab = true -- Inserta espacios en lugar de tabuladores reales.
opt.autoindent = true
opt.colorcolumn = "100"

-- Interfaz general.
opt.mouse = "a"          -- Permite usar el raton en todos los modos.
opt.termguicolors = true -- Habilita colores de 24 bits.


-- LazyVim mantiene el autoformato disponible bajo demanda, pero no formatea
-- automaticamente al guardar porque esa era la preferencia personal.
vim.g.autoformat = false

-- En una sesion local se usa el portapapeles del sistema. En SSH se deja que
-- remote_clipboard.lua configure OSC52 o wl-copy segun el entorno disponible.
local in_ssh = vim.env.SSH_TTY ~= nil or vim.env.SSH_CONNECTION ~= nil
if not in_ssh then
  opt.clipboard = "unnamedplus"
end

opt.wrap = true
opt.linebreak = true

opt.spelllang = { "es", "en" }
opt.spell = true


-- Esta configuracion conserva el soporte especial de tmux, SSH y Herdr.
require("config.remote_clipboard").setup()
