return {
	"stevearc/oil.nvim",
	lazy = false,
	dependencies = {
		-- "echasnovski/mini.icons",
		"3rd/image.nvim",
	},
	keys = {
		-- { "-", "<CMD>Oil<CR>", desc = "Open current directory" },
		{
			-- TODO this is not using the :h of the local file dir
			"<leader>n",
			function()
				vim.ui.input(
					{ prompt = "New file path: ", default = vim.fn.expand("%:p:h") .. "/", completion = "file" },
					function(path)
						if path and path ~= "" then
							local dir = vim.fn.fnamemodify(path, ":h")
							if dir ~= "" and vim.fn.isdirectory(dir) == 0 then
								vim.fn.mkdir(dir, "p")
							end
							vim.cmd("edit " .. path)
						end
					end
				)
			end,
			desc = "New file",
		},
	},

	config = function()
		require("oil").setup({
			columns = {},
			default_file_explorer = false,
            -- skip_confirm_for_simple_edits = true, issuse here 
			keymaps = {
				["q"] = "actions.close",
				["<C-h>"] = false,
				["<S-->"] = "actions.parent",
			},
			preview_win = {
				border = "rounded",
				-- image.nvim hijacks via BufWinEnter/WinNew pattern matching on the
				-- buffer name; scratch buffers are unnamed so they can never be
				-- hijacked. "load" keeps the file path as the buffer name so
				-- image.nvim's hijack autocmds match and render the image.
				preview_method = "load",
			},
			delete_to_trash = true,
			view_options = {
				show_hidden = true,
				is_always_hidden = function(name, bufnr)
					local m = name:match("^..$") or name:match("^.git$")
					return m ~= nil
				end,
			},
		})

		vim.keymap.set("n", "<leader>-", function()
			require("oil").open(vim.fn.getcwd())
		end, { desc = "Open root cwd dir" })

		vim.api.nvim_create_autocmd("User", {
			pattern = "OilEnter",
			callback = vim.schedule_wrap(function(args)
				local oil = require("oil")
				if vim.api.nvim_get_current_buf() == args.data.buf then
					vim.defer_fn(function()
						if oil.get_cursor_entry() then
							oil.open_preview()
						end
					end, 50)
				end
			end),
		})
	end,
}
