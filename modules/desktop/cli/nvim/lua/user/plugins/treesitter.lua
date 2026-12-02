-- Treesitter config for Neovim 0.12+
-- Highlighting and folds are built into Neovim. Indentation is not, so the
-- nvim-treesitter (main branch) indentexpr is used for it. Parsers and queries
-- are provided by nix (see ../../../default.nix), not installed by the plugin.

vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		-- Auto-start treesitter highlighting for all filetypes
		if not pcall(vim.treesitter.start, args.buf) then
			return
		end

		-- Use treesitter indentation for filetypes that have an indents query
		-- but no indent script of their own (e.g. nix). Without an indentexpr,
		-- 'smartindent' applies and strips the indent from lines starting
		-- with '#'. Filetypes with an existing indent script keep it.
		local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
		if vim.bo[args.buf].indentexpr == "" and lang and vim.treesitter.query.get(lang, "indents") then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

return {
	{
		-- Only used for its indentexpr. Must be the main branch: master is
		-- frozen and incompatible with Neovim 0.12.
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main", -- new rewrite; required for the move/select/swap submodule API used below
		lazy = false,
		config = function()
			require("nvim-treesitter-textobjects").setup()

			-- Textobject keymaps
			local move = require("nvim-treesitter-textobjects.move")
			local select = require("nvim-treesitter-textobjects.select")
			local swap = require("nvim-treesitter-textobjects.swap")

			-- Select
			local select_maps = {
				["aa"] = "@parameter.outer",
				["ia"] = "@parameter.inner",
				["af"] = "@function.outer",
				["if"] = "@function.inner",
				["ac"] = "@class.outer",
				["ic"] = "@class.inner",
			}
			for key, query in pairs(select_maps) do
				vim.keymap.set({ "x", "o" }, key, function()
					select.select_textobject(query, "textobjects")
				end)
			end

			-- Move
			local move_maps = {
				["]m"] = { "@function.outer", "goto_next_start" },
				["]]"] = { "@class.outer", "goto_next_start" },
				["]M"] = { "@function.outer", "goto_next_end" },
				["]["] = { "@class.outer", "goto_next_end" },
				["[m"] = { "@function.outer", "goto_previous_start" },
				["[["] = { "@class.outer", "goto_previous_start" },
				["[M"] = { "@function.outer", "goto_previous_end" },
				["[]"] = { "@class.outer", "goto_previous_end" },
			}
			for key, val in pairs(move_maps) do
				vim.keymap.set({ "n", "x", "o" }, key, function()
					move[val[2]](val[1], "textobjects")
				end)
			end

			-- Swap
			vim.keymap.set("n", "<leader>a", function()
				swap.swap_next("@parameter.inner", "textobjects")
			end)
			vim.keymap.set("n", "<leader>A", function()
				swap.swap_previous("@parameter.inner", "textobjects")
			end)
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		lazy = false,
		opts = {
			max_lines = 10,
			multiline_threshold = 1,
		},
		keys = {
			{
				"[C",
				function()
					require("treesitter-context").go_to_context(vim.v.count1)
				end,
				silent = true,
			},
		},
	},
}
