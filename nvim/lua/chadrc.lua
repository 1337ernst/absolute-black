---@type ChadrcConfig
local M = {}

--                           ╭────────────────────────────╮
--                           │            THEME          │
--                           │            TEMA            │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Base46 theme, transparency and highlight overrides.
-- Tema Base46 transparencia y colores personalizados.
M.base46 = {
	theme = "vscode_dark",
	transparency = true,

hl_override = {

-- @1337ernst  󰻞 : Dashboard.
NvDashAscii = { fg = "#ffffff", bg = "NONE" },
NvDashButtons = { fg = "#d0d0d0", bg = "NONE" },

-- @1337ernst  󰻞 : File tree: directories (icons and names) and file names in white.
-- Arbol de archivos: directorio (iconos y nombres) y archivos en blanco.
NvimTreeFolderIcon = { fg = "#ffffff" },
NvimTreeFolderName = { fg = "#ffffff" },
NvimTreeOpenedFolderName = { fg = "#ffffff", bold = true },
NvimTreeEmptyFolderName = { fg = "#ffffff" },
NvimTreeRootFolder = { fg = "#ffffff", bold = true },
NvimTreeNormal = { fg = "#ffffff", bg = "NONE" },
NvimTreeNormalNC = { fg = "#ffffff", bg = "NONE" },
NvimTreeSpecialFile = { fg = "#ffffff" },
NvimTreeExecFile = { fg = "#ffffff" },
NvimTreeSymlink = { fg = "#ffffff" },
NvimTreeIndentMarker = { fg = "#606060" },

-- @1337ernst  󰻞 : Statusline: mode block (NORMAL, INSERT, VISUAL...).
-- Barra de estado: bloque de modo (NORMAL, INSERT, VISUAL...).
St_NormalMode = { fg = "#000000", bg = "#e0e0e0", bold = true },
St_InsertMode = { fg = "#000000", bg = "#ffffff", bold = true },
St_VisualMode = { fg = "#000000", bg = "#a0a0a0", bold = true },
St_ReplaceMode = { fg = "#000000", bg = "#808080", bold = true },
St_CommandMode = { fg = "#000000", bg = "#c0c0c0", bold = true },
St_TerminalMode = { fg = "#000000", bg = "#c0c0c0", bold = true },
St_SelectMode = { fg = "#000000", bg = "#a0a0a0", bold = true },
St_ConfirmMode = { fg = "#000000", bg = "#c0c0c0", bold = true },
St_NTerminalMode = { fg = "#000000", bg = "#c0c0c0", bold = true },

-- @1337ernst  󰻞 : Statusline: arrows after the mode block.
-- Barra de estado: flechas despues del bloque de modo.
St_NormalModeSep = { fg = "#e0e0e0", bg = "#303030" },
St_InsertModeSep = { fg = "#ffffff", bg = "#303030" },
St_VisualModeSep = { fg = "#a0a0a0", bg = "#303030" },
St_ReplaceModeSep = { fg = "#808080", bg = "#303030" },
St_CommandModeSep = { fg = "#c0c0c0", bg = "#303030" },
St_TerminalModeSep = { fg = "#c0c0c0", bg = "#303030" },
St_SelectModeSep = { fg = "#a0a0a0", bg = "#303030" },
St_ConfirmModeSep = { fg = "#c0c0c0", bg = "#303030" },
St_NTerminalModeSep = { fg = "#c0c0c0", bg = "#303030" },

St_EmptySpace = { fg = "#303030", bg = "#303030" },

-- @1337ernst  󰻞 : Statusline: file block.
-- Barra de estado: bloque del archivo.
-- St_file = { fg = "#e0e0e0", bg = "#303030" },
St_file_sep = { fg = "#303030", bg = "NONE" },
    
-- @1337ernst  󰻞 : Statusline: directory block.
-- Barra de estado: bloque del directorio.
St_cwd_icon = { fg = "#000000", bg = "#c0c0c0" },
St_cwd_text = { fg = "#e0e0e0", bg = "#303030" },
St_cwd_sep = { fg = "#c0c0c0", bg = "NONE" },

-- @1337ernst  󰻞 : Statusline: position block, lowercase and capitalized variants.
-- Barra de estado: bloque de posicion, variantes en minusculas y capitalizada.
St_pos_icon = { fg = "#000000", bg = "#c0c0c0" },
St_pos_text = { fg = "#e0e0e0", bg = "#303030" },
St_pos_sep = { fg = "#c0c0c0", bg = "NONE" },
St_Pos_icon = { fg = "#000000", bg = "#c0c0c0" },
St_Pos_text = { fg = "#e0e0e0", bg = "#303030" },
St_Pos_sep = { fg = "#c0c0c0", bg = "NONE" },
},
}

--                           ╭────────────────────────────╮
--                           │           HEADER          │
--                           │          CABECERA          │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Dashboard header (NEOVIM in ANSI Shadow font).
-- Cabecera del dashboard (NEOVIM en fuente ANSI Shadow).
local header = {
	"",
	"███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
	"████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
	"██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
	"██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
	"██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
	"╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
	"",
}

local max_width = 0
for _, line in ipairs(header) do
max_width = math.max(max_width, vim.fn.strwidth(line))
end
for i, line in ipairs(header) do
header[i] = line .. string.rep(" ", max_width - vim.fn.strwidth(line))
end

--                           ╭────────────────────────────╮
--                           │           BUTTONS         │
--                           │           BOTONES          │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Dashboard buttons and their shortcut keys.
-- Botones de l dashboard y sus teclas de atajo.
M.nvdash = {
load_on_startup = true,
header = header,
buttons = {
{ txt = "\xEF\x80\x96  New File", keys = "n", cmd = "enew" },
{ txt = "\xEF\x80\x82  Find File", keys = "f", cmd = "Telescope find_files" },
{ txt = "\xEF\x87\x9A  Recent Files", keys = "r", cmd = "Telescope oldfiles" },
{ txt = "\xEF\x81\xBB  File Tree", keys = "e", cmd = "NvimTreeToggle" },
{ txt = "\xEE\x82\xA0  Git Status", keys = "g", cmd = "Telescope git_status" },
{ txt = "\u{f15c}  Find Word", keys = "w", cmd = "Telescope live_grep" },
{ txt = "\u{f02e}  Bookmarks", keys = "b", cmd = "Telescope marks" },
{ txt = "\u{f53f}  Themes", keys = "t", cmd = "Telescope themes" },
{ txt = "\u{f059}  Cheatsheet", keys = "h", cmd = "NvCheatsheet" },
{ txt = "\u{f085}  Mason", keys = "m", cmd = "Mason" },
{ txt = "\u{f0ad}  Plugins", keys = "l", cmd = "Lazy" },
{ txt = "\xEF\x80\x93  Config", keys = "c", cmd = "edit ~/.config/nvim/lua/chadrc.lua" },
{ txt = "\xEF\x82\x8B  Quit", keys = "q", cmd = "qa" },
},
}

--                           ╭────────────────────────────╮
--                           │         CENTERING         │
--                           │          CENTRADO          │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Vertical centering of the dashboard based on the window height.
-- Centrado vertical del dashboard segun el alto de la ventana.
local content_h = #header + #M.nvdash.buttons * 2
local top = math.max(0, math.floor((vim.o.lines - content_h) / 2) - 2)
for _ = 1, top do
table.insert(header, 1, "")
end

return M
