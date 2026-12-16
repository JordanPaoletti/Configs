-- LSP lazyvim config
return {
	-- LSPs
    -- see: https://github.com/neovim/nvim-lspconfig
	-- servers: https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
	{
		"neovim/nvim-lspconfig",
        lazy = false,
        dependencies = {
            -- coq: https://github.com/ms-jpq/coq_nvim?tab=readme-ov-file#lazynvim
            { "ms-jpq/coq_nvim", branch = "coq" }, -- main
            { "ms-jpq/coq.artifacts", branch = "artifacts" }, -- snippets
        },
        init = function()
            vim.g.coq_settings = {
                -- off so COQ doesn't bind <tab>/<s-tab> to menu selection;
                -- use <c-n>/<c-p> for that. The useful rest is re-added below,
                -- and <cr> is handled by nvim-autopairs (plugins/init.lua).
                keymap = { recommended = false },
                clients = {
                    -- servers resolve auto-import edits lazily; 0.09s is too tight
                    lsp = { resolve_timeout = 0.5 },
                    -- rank path completions above buffer words / snippets
                    paths = { weight_adjust = 2.0 },
                },
            }

            -- close the completion menu before these keys act (COQ "recommended" behaviour)
            for _, key in ipairs({ '<esc>', '<c-c>', '<c-w>', '<c-u>', '<c-r>' }) do
                vim.keymap.set('i', key, function()
                    return (vim.fn.pumvisible() == 1 and '<c-e>' or '') .. key
                end, { expr = true, noremap = true })
            end

            -- <tab> / <s-tab> jump through snippet placeholders, else behave normally
            vim.keymap.set({ 'i', 's' }, '<tab>', function()
                if vim.snippet.active({ direction = 1 }) then
                    vim.schedule(function() vim.snippet.jump(1) end)
                    return ''
                end
                return '<tab>'
            end, { expr = true })
            vim.keymap.set({ 'i', 's' }, '<s-tab>', function()
                if vim.snippet.active({ direction = -1 }) then
                    vim.schedule(function() vim.snippet.jump(-1) end)
                    return ''
                end
                return '<s-tab>'
            end, { expr = true })
        end,
		config = function()
			local server_settings = {
				lua_ls = {},
				nil_ls = {},
				nixd = {},
                clojure = {},
				jedi_language_server = {},
				rust_analyzer = {},
			}

			for server, settings in pairs(server_settings) do
				-- advertise COQ's capabilities (resolveSupport for additionalTextEdits,
				-- needed for auto-import edits)
				vim.lsp.config(server, require("coq").lsp_ensure_capabilities(settings))
				vim.lsp.enable(server)
			end
		end,
	},

    -- language support
    {
        "hylang/vim-hy",
    },

	-- Navigation
	{
		"stevearc/aerial.nvim",
		opts = {
			backends = { "lsp", "treesitter", "markdown" },
		},
		dependencies = {
			-- nvim-treesitter is not needed: aerial's treesitter backend uses
			-- the builtin vim.treesitter API and ships its own queries.
			"nvim-tree/nvim-web-devicons",
		},
		keys = {
			{
				"<leader><leader>a",
				"<cmd>AerialToggle!<CR>",
				desc = "Toggle Aerial Navigation Window",
			},
		},
	},

	-- Diagnostics
	{
		"folke/trouble.nvim",
		opts = {},
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
		},
	},
}
