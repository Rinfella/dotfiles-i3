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

    -- Neo-tree
    {
        "nvim-neo-tree/neo-tree.nvim",
        cmd = "Neotree",
        dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
        opts = {
            -- Fix "E95: Buffer with this name already exists": auto-session
            -- restores a stale neo-tree buffer whose name then collides when the
            -- tree is re-opened. This drops those broken buffers after restore.
            auto_clean_after_session_restore = true,
            window = { width = 30 },
            filesystem = { follow_current_file = { enabled = true } },
        },
    },

    -- Gitsigns
    {
        "lewis6991/gitsigns.nvim",
        event = "BufRead",
        opts = {},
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
            { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer Local Keymaps" },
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
            map("n", "<leader>a", function() harpoon:list():add() end, { desc = "Harpoon: Mark File" })
            map("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon: Menu" })
            map("n", "<leader>1", function() harpoon:list():select(1) end, { desc = "Harpoon: File 1" })
            map("n", "<leader>2", function() harpoon:list():select(2) end, { desc = "Harpoon: File 2" })
            map("n", "<leader>3", function() harpoon:list():select(3) end, { desc = "Harpoon: File 3" })
            map("n", "<leader>4", function() harpoon:list():select(4) end, { desc = "Harpoon: File 4" })
            map("n", "<leader>H", function() harpoon:list():prev() end, { desc = "Harpoon: Prev" })
            map("n", "<leader>L", function() harpoon:list():next() end, { desc = "Harpoon: Next" })
        end,
    },
}
