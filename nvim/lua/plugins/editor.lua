-- lua/plugins/editor.lua
return {
    -- Telescope
    {
        "nvim-telescope/telescope.nvim",
        cmd = "Telescope",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope-file-browser.nvim",
        },
        config = function()
            require("telescope").setup({
                defaults = {
                    file_ignore_patterns = { ".git/", "node_modules", "__pycache__", ".venv" },
                    path_display = { "smart" },
                    mappings = {
                        i = {
                            ["<C-j>"] = "move_selection_next",
                            ["<C-k>"] = "move_selection_previous",
                        },
                    },
                },
            })
            pcall(require("telescope").load_extension, "file_browser")
        end,
    },

    -- Lazygit
    {
        "kdheepak/lazygit.nvim",
        cmd = "Lazygit",
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- Gitsigns
    {
        "lewis6991/gitsigns.nvim",
        event = "BufRead",
        opts = {},
    },

    -- nvim-tree: traditional sidebar filesystem explorer
    {
        "nvim-tree/nvim-tree.lua",
        version = "*",
        lazy = false,
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            vim.g.loaded_netrw = 1
            vim.g.loaded_netrwPlugin = 1
            require("nvim-tree").setup({
                view = {
                    width = 30,
                    side = "left",
                    cursorline = true,
                    signcolumn = "yes",
                },
                renderer = {
                    group_empty = true,
                    highlight_git = true,
                    highlight_opened_files = "none",
                    highlight_modified = "all",
                    root_folder_label = ":t",
                    indent_markers = { enable = true },
                    icons = {
                        show = {
                            file = true,
                            folder = true,
                            folder_arrow = true,
                            git = true,
                        },
                        glyphs = {
                            default = "",
                            symlink = "",
                            bookmark = "󰆤",
                            modified = "●",
                            folder = {
                                arrow_closed = "",
                                arrow_open = "",
                                default = "",
                                open = "",
                                empty = "",
                                empty_open = "",
                                symlink = "",
                                symlink_open = "",
                            },
                            git = {
                                unstaged = "✗",
                                staged = "✓",
                                unmerged = "",
                                renamed = "➜",
                                untracked = "★",
                                deleted = "",
                                ignored = "◌",
                            },
                        },
                    },
                },
                filters = { dotfiles = false, git_ignored = false },
                git = {
                    enable = true,
                    show_on_dirs = true,
                },
                respect_buf_cwd = true,
                on_attach = function(bufnr)
                    local api = require("nvim-tree.api")
                    local function opts(desc)
                        return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
                    end
                    -- Keep enter working as default open/edit
                    vim.keymap.set("n", "<CR>", api.node.open.edit, opts("Open"))
                    -- 'l' toggles expand/collapse for directories, open file normally
                    vim.keymap.set("n", "l", api.node.open.edit, opts("Expand Directory / Open File"))
                    -- 'h' collapses directory node
                    vim.keymap.set("n", "h", api.node.navigate.parent_close, opts("Collapse Directory"))
                    -- 'H' toggles hidden/dotfiles visibility
                    vim.keymap.set("n", "H", api.filter.dotfiles.toggle, opts("Toggle Dotfiles"))

                    -- Dim highlight ignored files, similar to neo-tree
                    vim.api.nvim_set_hl(0, "NvimTreeGitIgnored", { fg = "#6c6c6c" })
                    local ns = vim.api.nvim_create_namespace("NvimTreeGitIgnore")
                    local function highlight_git_ignored()
                        local lines = vim.api.nvim_buf_line_count(bufnr)
                        for i = 0, lines - 1 do
                            local node = api.tree.get_node_at_line(i)
                            if node and node.git_status == "ignored" then
                                vim.api.nvim_buf_add_highlight(bufnr, ns, "NvimTreeGitIgnored", i, 0, -1)
                            end
                        end
                    end
                    vim.api.nvim_create_autocmd("BufEnter", {
                        buffer = bufnr,
                        callback = highlight_git_ignored,
                    })

                    -- 'gr': change root if directory, else open file (avoids Ctrl+Enter terminal issues)
                    vim.keymap.set("n", "gr", function()
                        local api = require("nvim-tree.api")
                        local node = api.tree.get_node_under_cursor()
                        if node and node.type == "directory" then
                            api.tree.change_root(node.absolute_path)
                        else
                            api.node.open.edit()
                        end
                    end, opts("Change Root or Open"))

                    -- Restore default split keys
                    vim.keymap.set("n", "s", api.node.open.horizontal, opts("Open: Horizontal Split"))
                    vim.keymap.set("n", "v", api.node.open.vertical, opts("Open: Vertical Split"))
                    vim.keymap.set("n", "i", api.node.open.vertical, opts("Open: Vertical Split"))
                    vim.keymap.set("n", "t", api.node.open.tab, opts("Open: New Tab"))
                end,
            })
        end,
    },

    -- Alpha: Neovim Dashboard (setup handled in autocmds.lua for dashboard/startup gating)
    {
        "goolord/alpha-nvim",
        event = "VimEnter",
        config = function()
            -- alpha.setup is called from autocmds.lua to avoid double setup
        end,
    },

    -- Which-Key
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            spec = {
                { "<leader>f", group = "Find" },
                { "<leader>g", group = "Git" },
                { "<leader>x", group = "Trouble" },
                { "<leader>n", group = "Notes (Obsidian)" },
                { "<leader>t", group = "Terminal" },
                { "<leader>c", group = "Code" },
                { "<leader>9", group = "99 (AI)" },
                { "<leader>m", group = "Markdown" },
            },
        },
        keys = {
            {
                "<leader>?",
                function()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps",
            },
        },
    },

    -- Autopairs
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },

    -- Trouble
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        opts = {},
    },

    -- Harpoon v2 (fast file marks)
    {
        "ThePrimeagen/harpoon",
        branch = "harpoon2",
        event = "VeryLazy",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local harpoon = require("harpoon")
            harpoon:setup()
            local map = vim.keymap.set
            map("n", "<leader>a", function()
                harpoon:list():add()
            end, { desc = "Harpoon: Mark File" })
            map("n", "<C-e>", function()
                harpoon.ui:toggle_quick_menu(harpoon:list())
            end, { desc = "Harpoon: Menu" })
            map("n", "<leader>1", function()
                harpoon:list():select(1)
            end, { desc = "Harpoon: File 1" })
            map("n", "<leader>2", function()
                harpoon:list():select(2)
            end, { desc = "Harpoon: File 2" })
            map("n", "<leader>3", function()
                harpoon:list():select(3)
            end, { desc = "Harpoon: File 3" })
            map("n", "<leader>4", function()
                harpoon:list():select(4)
            end, { desc = "Harpoon: File 4" })
            map("n", "<leader>H", function()
                harpoon:list():prev()
            end, { desc = "Harpoon: Prev" })
            map("n", "<leader>L", function()
                harpoon:list():next()
            end, { desc = "Harpoon: Next" })
        end,
    },
}
