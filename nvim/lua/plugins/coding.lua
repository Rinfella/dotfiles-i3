-- lua/plugins/coding.lua
return {
    -- Mason (installer) + declarative tool installer
    {
        "williamboman/mason.nvim",
        lazy = false, -- must load early so mason/bin is on PATH for conform + LSP
        opts = { ui = { border = "rounded" } },
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = { "williamboman/mason.nvim" },
        event = "VeryLazy",
        opts = {
            ensure_installed = {
                -- LSP servers (resolve in config/lsp.lua, sourced from mason/bin)
                "pyright",
                "intelephense",
                "lua-language-server",
                "html-lsp",  -- vscode-html-language-server
                "css-lsp",   -- vscode-css-language-server
                "json-lsp",  -- vscode-json-language-server
                "gopls",
                "typescript-language-server",
                "terraform-ls",
                "ansible-language-server",
                "sqls",
                "dockerfile-language-server",
                "yaml-language-server",
                "bash-language-server",
                "taplo",

                -- Formatters not covered by uv/composer/mise (prebuilt, no sudo)
                "stylua",
                "shfmt",
                "prettier",
                "goimports",
            },
            auto_update = false,
            run_on_start = true,
            start_delay = 2000,
        },
    },

    -- Completion Engine
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
            "rafamadriz/friendly-snippets",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")
            require("luasnip.loaders.from_vscode").lazy_load()

            local has_words_before = function()
                local line, col = unpack(vim.api.nvim_win_get_cursor(0))
                return col > 1 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col - 1, col - 1):match("%s") == nil
            end

            cmp.setup({
                snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
                mapping = cmp.mapping.preset.insert({
                    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        elseif has_words_before() then
                            cmp.complete()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                    { name = "path" },
                }),
            })
        end,
    },

    -- Treesitter - Disabled. Neovim 0.12+ has built-in treesitter support.
    -- Using native: syntax highlighting, indentation via vim.treesitter API
    -- To enable: install parsers via :TSInstall or :lua vim.treesitter.start()
    -- {
    --     "nvim-treesitter/nvim-treesitter",
    -- },

    -- Multi-cursor (No native alternative)
    {
        "mg979/vim-visual-multi",
        event = "BufRead",
    },

    -- Lightweight formatter; format-on-save via conform.nvim
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        keys = {
            { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end, desc = "Format Buffer" },
        },
        opts = {
            formatters_by_ft = {
                lua = { "stylua" },
                -- Python: ruff via `uv tool install ruff` (uv-managed, black-compatible)
                python = { "ruff_organize_imports", "ruff_format" },
                -- PHP: Laravel Pint via `composer global require laravel/pint` (yerd/composer)
                php = { "pint" },
                go = { "goimports" },
                rust = { "rustfmt" },
                javascript = { "prettier" },
                typescript = { "prettier" },
                json = { "prettier" },
                yaml = { "prettier" },
                markdown = { "prettier" },
                sh = { "shfmt" },
                bash = { "shfmt" },
            },
            default_format_opts = { lsp_format = "fallback" },
            format_on_save = function(bufnr)
                if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
                return { timeout_ms = 500, lsp_format = "fallback" }
            end,
        },
        config = function(_, opts)
            require("conform").setup(opts)
            vim.api.nvim_create_user_command("FormatDisable", function(a)
                if a.bang then vim.b.disable_autoformat = true else vim.g.disable_autoformat = true end
            end, { bang = true, desc = "Disable format-on-save" })
            vim.api.nvim_create_user_command("FormatEnable", function()
                vim.b.disable_autoformat = false
                vim.g.disable_autoformat = false
            end, { desc = "Enable format-on-save" })
        end,
        init = function()
            vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
        end,
    },
}
