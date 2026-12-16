-- lua/config/autocmds.lua
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup
local lsp = require("config.lsp")

-- Blade filetype detection (before FileType autocmd triggers)
vim.filetype.add({
    pattern = { [".*%.blade%.php$"] = "blade" },
})

-- 1. Native LSP Start (Replaces lspconfig)
autocmd("FileType", {
    pattern = {
        "python",
        "php",
        "blade",
        "lua",
        "html",
        "css",
        "json",
        "go",
        "rust",
        "typescript",
        "javascript",
        "terraform",
        "ansible",
        "yaml.ansible",
        "sql",
        "dockerfile",
        "yaml",
        "toml",
        "sh",
        "bash",
    },
    callback = function(args)
        local ft_map = {
            python = { "python" },
            php = { "php", "laravel_lsp" },
            blade = { "laravel_lsp" },
            lua = { "lua" },
            html = { "html" },
            css = { "css" },
            json = { "json" },
            go = { "go" },
            rust = { "rust" },
            typescript = { "typescript" },
            javascript = { "javascript" },
            terraform = { "terraform" },
            ansible = { "ansible" },
            ["yaml.ansible"] = { "ansible" },
            sql = { "sql" },
            dockerfile = { "dockerfile" },
            yaml = { "yaml" },
            toml = { "toml" },
            sh = { "bash" },
            bash = { "bash" },
        }
        local servers = ft_map[args.match]
        if servers then
            for _, server in ipairs(servers) do
                lsp.start(server)
            end
        end
    end,
})

-- 2. Native Auto-Save
autocmd({ "FocusLost", "BufLeave" }, {
    group = augroup("NativeAutoSave", { clear = true }),
    callback = function()
        if vim.bo.modified and vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
            vim.cmd("silent! update")
        end
    end,
})

-- 3. LSP Attach (Keymaps & Buffer Settings — Formatting is managed exclusively by conform.nvim)
autocmd("LspAttach", {
    group = augroup("NativeLspAttach", { clear = true }),
    callback = function(args)
        -- Keymaps specific to LSP buffers
        local opts = { buffer = args.buf, desc = "LSP" }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
    end,
})

-- 4. Yank Highlight
autocmd("TextYankPost", {
    callback = function()
        vim.hl.on_yank()
    end,
})

-- Autocmd for opening directory as `nvim .` using telescope file browser
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        local alpha = require("alpha")
        local dashboard = require("alpha.themes.dashboard")
        local arg = vim.fn.argv()[1]
        local bufs = vim.api.nvim_list_bufs()
        local bufs_loaded = 0
        for _, b in ipairs(bufs) do
            if vim.api.nvim_buf_is_loaded(b) then
                bufs_loaded = bufs_loaded + 1
            end
        end

        if arg and vim.fn.isdirectory(arg) == 1 then
            vim.cmd.cd(arg)
            require("telescope").extensions.file_browser.file_browser({ path = arg })
        elseif bufs_loaded == 1 and vim.fn.argc() == 0 then
            alpha.setup(dashboard.config)
        end

        vim.defer_fn(function()
            if require("lazy.status").has_updates() then
                vim.notify("🔄 Plugin updates available! Run :Lazy to update", vim.log.levels.INFO)
            end
        end, 3000)
    end,
})

-- 6. Open current markdown file in Obsidian GUI app
vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function(args)
        vim.keymap.set("n", "<leader>mp", function()
            local file = vim.fn.expand("%:p")
            vim.fn.jobstart({ "obsidian", file }, { detach = true })
        end, { buffer = args.buf, desc = "Open in Obsidian" })
    end,
})
