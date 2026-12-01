-- lua/config/lsp.lua
local M = {}

-- 1. Define Server Configs
M.servers = {
    python = {
        binary = "pyright-langserver",
        args = { "--stdio" },
        root = { "pyproject.toml", "uv.lock", "setup.py", ".git" },
    },
    php = {
        binary = "intelephense",
        args = { "--stdio" },
        root = { "composer.json", ".git" },
        init_options = { storagePath = vim.fn.stdpath("cache") },
    },
    laravel_lsp = {
        binary = "laravel-lsp",
        root = { "artisan", "composer.json", ".git" },
        init_options = {
            phpEnvironment = "auto",
        },
    },
    lua = {
        binary = "lua-language-server",
        root = { ".luarc.json", ".git" },
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
    },
    html = {
        binary = "vscode-html-language-server",
        args = { "--stdio" },
        root = { ".git" },
    },
    css = {
        binary = "vscode-css-language-server",
        args = { "--stdio" },
        root = { ".git" },
    },
    json = {
        binary = "vscode-json-language-server",
        args = { "--stdio" },
        root = { ".git" },
    },
    go = {
        binary = "gopls",
        root = { "go.mod", ".git" },
    },
    rust = {
        binary = "rust-analyzer",
        root = { "Cargo.toml", ".git" },
    },
    typescript = {
        binary = "typescript-language-server",
        args = { "--stdio" },
        root = { "package.json", "tsconfig.json", ".git" },
    },
    javascript = {
        binary = "typescript-language-server",
        args = { "--stdio" },
        root = { "package.json", ".git" },
    },
    terraform = {
        binary = "terraform-ls",
        root = { ".terraform.lock.hcl", ".git" },
    },
    ansible = {
        binary = "ansible-language-server",
        root = { ".git" },
    },
    sql = {
        binary = "sqls",
        root = { ".sqls", ".git" },
    },
    dockerfile = {
        binary = "dockerfile-language-server",
        args = { "--stdio" },
        root = { ".git" },
    },
    yaml = {
        binary = "yaml-language-server",
        args = { "--stdio" },
        root = { ".git" },
    },
    bash = {
        binary = "bash-language-server",
        args = { "start" },
        root = { ".git" },
    },
    toml = {
        binary = "taplo",
        args = { "lsp", "stdio" },
        root = { ".git", "Cargo.toml", "pyproject.toml" },
    },
}

-- 2. Helper to find binary in Mason, Composer global, or System
local function get_cmd(name)
    local mason_path = vim.fn.stdpath("data") .. "/mason/bin/" .. name
    local composer_bin = vim.fn.expand("$HOME") .. "/.config/composer/vendor/bin/" .. name
    if vim.loop.fs_stat(mason_path) then
        return { mason_path }
    elseif vim.loop.fs_stat(composer_bin) then
        return { composer_bin }
    elseif vim.fn.executable(name) == 1 then
        return { name }
    end
    return nil
end

-- 3. The Start Function
function M.start(server_key)
    local config = M.servers[server_key]
    if not config then return end

    local cmd = get_cmd(config.binary)
    if not cmd then return end

    if config.args then vim.list_extend(cmd, config.args) end

    local ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
    local capabilities = ok and cmp_lsp.default_capabilities() or vim.lsp.protocol.make_client_capabilities()

    -- Use Native LSP Start API
    vim.lsp.start({
        name = config.binary,
        cmd = cmd,
        root_dir = vim.fs.root(0, config.root) or vim.fn.getcwd(),
        settings = config.settings,
        init_options = config.init_options,
        capabilities = capabilities,
    })
end

return M
