# Neovim (`~/.config/nvim`)

Lazy-loaded Neovim configuration using `lazy.nvim` and Neovim's native `vim.lsp.start` API.

## Structure
- `init.lua` — Entry point (`<Space>` leader, loads `config.options`, `config.lazy`, `config.keymaps`, `config.autocmds`).
- `lua/config/lazy.lua` — Bootstraps `lazy.nvim` (`defaults = { lazy = true }`).
- `lua/config/lsp.lua` — Native `vim.lsp.start` registry (`python`, `php`, `laravel_lsp`, `lua`, `html`, `css`, `json`, `go`, `rust`, `typescript`, `javascript`, `terraform`, `ansible`, `sql`, `dockerfile`, `yaml`, `bash`, `toml`).
- `lua/config/autocmds.lua` — `FileType` LSP starter, `NativeAutoSave`, `LspAttach` keymaps, `VimEnter` (`nvim .` via `telescope-file-browser`), buffer-local `<leader>mp` Obsidian launcher.
- `lua/config/keymaps.lua` — Core, Telescope (`<leader>ff/fg/fb/fh`), Lazygit (`<leader>gg`), Trouble (`<leader>xx`), `vim.diagnostic.jump` (`[d`/`]d`), `99` visual (`<leader>9v/9V`), Obsidian (`<leader>n*` + markdown `gf`), ToggleTerm (`<leader>th/tf`).
- `lua/plugins/` — `editor.lua` (Telescope + `telescope-file-browser`, `lazygit.nvim`, Neo-tree, Gitsigns, Which-Key, Autopairs, Trouble, Harpoon), `coding.lua` (nvim-cmp, conform.nvim), `notes.lua` (obsidian.nvim, render-markdown, cheatsheet, `auto-session`), `ui.lua` (`tokyonight-night`), `99.lua`.
