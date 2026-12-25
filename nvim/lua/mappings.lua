--                           ╭────────────────────────────╮
--                           │          MAPPINGS         │
--                           │           ATAJOS           │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Load the NvChad defaults first, ours go after.
-- Carga primero los atajos de NvChad, los mios van despues.
require "nvchad.mappings"

local map = vim.keymap.set

--                           ╭────────────────────────────╮
--                           │         BASIC KEYS        │
--                           │       ATAJOS BASICOS       │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : ; opens command mode, jk leaves insert mode.
-- ; abre el modo comando, jk sale del modo insertar.
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- @1337ernst  󰻞 : Ctrl+s to save, even from insert mode. Uncomment if you want it.
-- Ctrl+s para guardar, hasta desde modo insertar. Descomenta si lo quieres.
-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

--                           ╭────────────────────────────╮
--                           │       DASHBOARD KEYS      │
--                           │     ATAJOS DE DASHBOARD    │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Keys that only work inside the dashboard buffer.
-- Teclas que solo funcionan dentro del buffer del dashboard.
local function setup_dashboard_keys(buf)
	local opts = { buffer = buf, nowait = true, silent = true }
	vim.keymap.set("n", "n", "<cmd>enew<cr>", opts)
	vim.keymap.set("n", "f", "<cmd>Telescope find_files<cr>", opts)
	vim.keymap.set("n", "r", "<cmd>Telescope oldfiles<cr>", opts)
	vim.keymap.set("n", "e", "<cmd>NvimTreeToggle<cr>", opts)
	vim.keymap.set("n", "g", "<cmd>Telescope git_status<cr>", opts)
	vim.keymap.set("n", "c", "<cmd>edit ~/.config/nvim/lua/chadrc.lua<cr>", opts)
	vim.keymap.set("n", "q", "<cmd>qa<cr>", opts)
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "nvdash",
	callback = function(args)
		setup_dashboard_keys(args.buf)
	end,
})

-- @1337ernst  󰻞 : If the dashboard is already open when this loads, set the keys now.
-- Si el dashboard ya esta abierto al cargar esto, pone las teclas ahora.
if vim.bo.filetype == "nvdash" then
	setup_dashboard_keys(vim.api.nvim_get_current_buf())
end
