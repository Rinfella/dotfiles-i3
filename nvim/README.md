# Neovim (`~/.config/nvim`)

Lazy-loaded config on `lazy.nvim`, using Neovim's native LSP (`vim.lsp.start`).

## Structure
- `init.lua` — Entry point (`<Space>` leader; loads `config.options`, `config.lazy`, `config.keymaps`, `config.autocmds`).
- `lua/config/lazy.lua` — Bootstraps `lazy.nvim` (`defaults = { lazy = true }`).
- `lua/config/lsp.lua` — Native `vim.lsp.start` registry (`python`, `php`, `laravel_lsp`, `lua`, `html`, `css`, `json`, `go`, `rust`, `typescript`, `javascript`, `terraform`, `ansible`, `sql`, `dockerfile`, `yaml`, `bash`, `toml`). Binaries resolve from `mason/bin`, Composer's global bin, or `PATH`.
- `lua/config/autocmds.lua` — `FileType` LSP starter (incl. `blade`, `yaml.ansible`), `NativeAutoSave`, `LspAttach` keymaps, `VimEnter` (`nvim .` via `telescope-file-browser`), buffer-local `<leader>mp` Obsidian launcher.
- `lua/config/keymaps.lua` — Core, Telescope (`<leader>ff/fg/fb/fh`), Lazygit (`<leader>gg`), Trouble (`<leader>xx`), `vim.diagnostic.jump` (`[d`/`]d`), `99` (`<leader>9v/9V`), Obsidian (`<leader>n*` + markdown `gf`), ToggleTerm (`<leader>th/tf`).
- `lua/plugins/` — `editor.lua` (Telescope, Lazygit, Neo-tree, Gitsigns, Which-Key, Autopairs, Trouble, Harpoon v2), `coding.lua` (Mason + mason-tool-installer, nvim-cmp, conform.nvim), `notes.lua` (Obsidian, render-markdown, cheatsheet, auto-session), `ui.lua` (`mini.icons` eager for devicons, tokyonight, lualine, noice, nvim-notify, alpha, indent-blankline, colorizer), `99.lua`.

## Tooling (no sudo)
- **LSP servers + language-agnostic formatters** (`stylua`, `shfmt`, `prettier`, `goimports`) — installed by `mason-tool-installer` into `~/.local/share/nvim/mason/bin` (auto-checked at startup, only installs what's missing).
- **Python** — `ruff` via `uv` (`uv tool install ruff`); conform runs `ruff_organize_imports` + `ruff_format`.
- **PHP** — Laravel **Pint** via Composer (`composer global require laravel/pint`, managed by yerd); conform runs `pint`.
- Other runtimes (Go, Node, rustfmt) come from `mise`/`pacman`.

## Formatting
- Format on save via `conform.nvim` (`<leader>cf` formats manually). Per-filetype map in `lua/plugins/coding.lua`.
- Toggle off with `:FormatDisable` / `:FormatEnable`.

## Notes
- `defaults = { lazy = true }`: every plugin needs a trigger (`event`/`cmd`/`keys`/`ft`). Hooks that only exist in a `config` function (e.g. Harpoon, 99) must have an `event`.
- Diagnostics UI is configured natively in `lua/config/options.lua`.