return {
	"saghen/blink.cmp",
	version = "1.*",
	dependencies = {
		{
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			dependencies = {
				"rafamadriz/friendly-snippets",
				"mikavilpas/blink-ripgrep.nvim",
			},
			config = function()
				local ls = require("luasnip")

				ls.config.setup({})

				require("luasnip.loaders.from_vscode").lazy_load()
			end,
		},
	},
	---@module 'blink.cmp'
	---@type blink.cmp.Config
	opts = {
		keymap = {
			preset = "default",
			["<C-t>"] = { "snippet_backward", "fallback" },
			["<C-g>"] = { "snippet_forward", "fallback" },
			["<Up>"] = false,
			["<Down>"] = false,
			["<C-space>"] = { function(cmp) cmp.show() end, },
			["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
		},
		cmdline = {
			completion = {
				menu = {
					auto_show = true,
				},
			},
			keymap = {
				preset = "inherit",
                ["<Tab>"] = { function(cmp) cmp.show() end, },
			},
		},
		-- cmdline = {
		-- 	keymap = {
		-- 		preset = "default",
		--
		-- 		-- ["<C-y>"] = { "accept", "fallback" },
		-- 	},
		-- },
		completion = {
			documentation = {
				auto_show = true,
				auto_show_delay_ms = 50,
				window = { border = "rounded" },
			},
			list = { selection = { preselect = true, auto_insert = false } },
			ghost_text = { enabled = true },
			menu = {
				border = "rounded",
				draw = {
					columns = {
						{ "label", "label_description", gap = 1 },
						{ "kind_icon", "kind", gap = 1 },
						{ "kind" },
					},
				},
			},
		},
		snippets = { preset = "luasnip" },
		signature = { enabled = true, window = { border = "rounded" } },
		fuzzy = { implementation = "prefer_rust_with_warning" },
		sources = {
			default = { "lazydev", "lsp", "path", "buffer", "snippets", "ripgrep" },
			-- default = { "lsp", "path", "snippets", "buffer", "ripgrep" },
			per_filetype = {
				sql = { "lsp", "dadbod", "snippets", "buffer" },
			},
			providers = {
				dadbod = {
					name = "Dadbod",
					module = "vim_dadbod_completion.blink",
				},
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100,
				},
				path = {
					opts = {
						get_cwd = function()
							return vim.fn.getcwd()
						end,
					},
				},
				ripgrep = {
					module = "blink-ripgrep",
					name = "Ripgrep",
					score_offset = -100,
					-- see the full configuration below for all available options
					---@module "blink-ripgrep"
					---@type blink-ripgrep.Options
					opts = {},
				},
			},
		},
	},
	opts_extend = { "sources.default" },
}
-- 	config = function(_, opts)
-- 		local blink = require("blink.cmp")
-- 		blink.setup(opts)
--
-- 		local mason_path = vim.fn.stdpath("data") .. "/mason/bin"
-- 		local capabilities = vim.lsp.protocol.make_client_capabilities()
-- 		capabilities = vim.tbl_deep_extend("force", capabilities, blink.get_lsp_capabilities())
--
-- 		-- Detect Love2D engine installation path (for runtime)
-- 		local love_path = nil
-- 		for _, p in ipairs({ "/usr/share/love", "/usr/lib/love", "/usr/local/share/love" }) do
-- 			if vim.fn.isdirectory(p) == 1 then
-- 				love_path = p
-- 				break
-- 			end
-- 		end
--
-- 		-- Detect Love2D API definitions (for lua_ls completions)
-- 		-- Clone from: https://github.com/EmmyLua/Emmy-love-api (EmmyLua definitions)
-- 		local love_api_root = nil
-- 		for _, p in ipairs({
-- 			vim.fn.expand("~/.local/share/love-api"),
-- 			vim.fn.expand("~/love-api"),
-- 			"/usr/local/share/love-api",
-- 			"/usr/share/love-api",
-- 		}) do
-- 			if vim.fn.isdirectory(p) == 1 then
-- 				love_api_root = p
-- 				break
-- 			end
-- 		end
--
-- 		local lua_ls_settings = {
-- 			Lua = {
-- 				diagnostics = { globals = { "vim", "love" } },
-- 				runtime = { version = "LuaJIT" },
-- 				workspace = {
-- 					library = {
-- 						vim.fn.stdpath("data") .. "/lazy/*/lua",
-- 						"/usr/share/nvim/runtime/lua",
-- 					},
-- 					checkThirdParty = false,
-- 				},
-- 				telemetry = { enable = false },
-- 			},
-- 		}
--
-- 		-- Add Love2D API root to userThirdParty (guarded: nil when not found)
-- 		if love_api_root then
-- 			lua_ls_settings.Lua.workspace.userThirdParty = { love_api_root }
-- 		end
--
-- 		-- Add Love2D engine path (runtime)
-- 		if love_path then
-- 			table.insert(lua_ls_settings.Lua.workspace.library, love_path)
-- 		end
--
-- 		-- Add Love2D API definitions (for completions)
-- 		if love_api_root then
-- 			table.insert(lua_ls_settings.Lua.workspace.library, love_api_root)
-- 			table.insert(lua_ls_settings.Lua.workspace.library, love_api_root .. "/api")
-- 			table.insert(lua_ls_settings.Lua.workspace.library, love_api_root .. "/modules")
-- 		else
-- 			-- Notify user how to get Love2D API completions
-- 			vim.schedule(function()
-- 				vim.notify(
-- 					"Love2D API definitions not found. For full Love2D completions (love.filesystem, love.graphics, etc.):\n"
-- 						.. "  git clone https://github.com/EmmyLua/Emmy-love-api ~/.local/share/love-api\n"
-- 						.. "Then restart Neovim.",
-- 					vim.log.levels.INFO,
-- 					{ title = "Love2D LSP" }
-- 				)
-- 			end)
-- 		end
--
-- 		vim.lsp.config("lua_ls", {
-- 			filetypes = { "lua" },
-- 			cmd = { mason_path .. "/lua-language-server" },
-- 			capabilities = capabilities,
-- 			settings = lua_ls_settings,
-- 		})
--
-- 		vim.lsp.config("pyright", {
-- 			filetypes = { "python" },
-- 			capabilities = capabilities,
-- 		})
--
-- 		vim.lsp.enable("lua_ls")
-- 		vim.lsp.enable("pyright")
--
-- 		vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpBorder", { fg = "#7aa2f7", bg = "NONE", bold = true })
-- 		vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelp", { bg = "#1e2030", fg = "#c0caf5" })
-- 		vim.api.nvim_set_hl(0, "BlinkCmpDocBorder", { fg = "#7aa2f7", bg = "NONE", bold = true })
-- 		vim.api.nvim_set_hl(0, "BlinkCmpDoc", { bg = "#1e2030", fg = "#c0caf5" })
-- 		vim.api.nvim_set_hl(0, "LspSignatureActiveParameter", { fg = "#ff9e64", bold = true })
--
-- 		vim.api.nvim_create_autocmd("LspAttach", {
-- 			callback = function(args)
-- 				local map = function(keys, func, desc)
-- 					vim.keymap.set("n", keys, func, { buffer = args.buf, desc = desc })
-- 				end
-- 				map("gd", vim.lsp.buf.definition, "Go to definition")
-- 				map("gr", vim.lsp.buf.references, "Go to references")
-- 				map("gi", vim.lsp.buf.implementation, "Go to implementation")
-- 				map("K", vim.lsp.buf.hover, "Hover")
-- 				map("<leader>cA", vim.lsp.buf.code_action, "Code action")
-- 				map("<leader>rn", vim.lsp.buf.rename, "Rename")
-- 				map("<leader>D", vim.lsp.buf.type_definition, "Type definition")
-- 			end,
-- 		})
-- 	end,
-- }}
