return {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {
        ensure_installed = {
            "ruff",
            "stylua",
            "luacheck",
            "lua-language-server",
            "sqls",
            "json-lsp"
        },
        automatic_enable = true,
    },
}
