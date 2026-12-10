-- lua/config/options.lua
local opt = vim.opt

-- General
vim.g.mapleader = " "
vim.g.maplocalleader = " "
opt.clipboard = "unnamedplus"
opt.termguicolors = true
opt.mouse = "a"
opt.undofile = true
opt.undodir = vim.fn.stdpath("data") .. "/undo"

-- Performance
opt.synmaxcol = 240
opt.updatetime = 50
opt.cursorline = true

-- Native Treesitter (Neovim 0.12+)
-- Syntax highlighting enabled by default in 0.12+

-- Numbers and Signs
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"

-- Formatting
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.wrap = true
opt.scrolloff = 8

-- Search
opt.ignorecase = true
opt.smartcase = true

-- UI Tweaks
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Disable unused providers
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- QOL: snappier keymaps (which-key), live substitute preview, save prompt, undo dir
opt.timeoutlen = 300
opt.ttimeoutlen = 10
opt.inccommand = "split"          -- live preview of :s/…/…/
opt.confirm = true                -- ask to save instead of failing on :q
opt.sessionoptions:append("localoptions")  -- silences auto-session warning
vim.fn.mkdir(vim.fn.stdpath("data") .. "/undo", "p")

-- Diagnostics UI (native, no plugin)
vim.diagnostic.config({
    virtual_text = { spacing = 2, prefix = "●" },
    severity_sort = true,
    float = { border = "rounded", source = true },
    update_in_insert = false,
    jump = { float = true },
})
