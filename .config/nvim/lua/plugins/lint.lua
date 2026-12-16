return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      lua = { "luacheck" },
      sql = { "sqlfluff" },
    }

    local mason_path = vim.fn.stdpath("data") .. "/mason/bin"
    lint.linters.luacheck.cmd = "/usr/bin/luacheck"

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      callback = function()
        local opts = nil
        if vim.bo.filetype == "sql" then
          local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
          if dir and dir ~= "." then
            opts = { cwd = dir }
          end
        end
        lint.try_lint(nil, opts)
      end,
    })
  end,
}
