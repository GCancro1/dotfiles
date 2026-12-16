return {
	{
		"kristijanhusak/vim-dadbod-ui",
		dependencies = {
			{ "tpope/vim-dadbod", lazy = true },
			{
				"kristijanhusak/vim-dadbod-completion",
				ft = { "sql", "mysql", "plsql" },
				lazy = true,
			},
		},
		cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
		init = function()
			vim.g.db_ui_use_nerd_fonts = 1
			vim.g.db_ui_show_help = 0
			vim.g.db_ui_winwidth = 40
			vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"

			-- Lab connections (dblab defaults from ~/db-lab/config.env).
			-- Add/override via :DBUIAddConnection; avoid committing real secrets.
			vim.g.dbs = {
				{
					name = "dblab-postgres",
					url = "postgresql://dblab:dblab@127.0.0.1:55432/dblab",
				},
				{
					name = "dblab-duckdb",
					url = "duckdb:"
						.. vim.fn.expand("~/db-lab/data/duckdb/tpch_sf1.duckdb"),
				},
			}
		end,
	},
}
