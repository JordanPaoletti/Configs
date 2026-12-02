-- https://github.com/folke/which-key.nvim
-- Shows a popup of available keybindings after a prefix key is pressed.
-- Labels come from each mapping's `desc`; groups below name the prefixes.
return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			spec = {
				{ "<leader>b", group = "Buffers" },
				{ "<leader>bw", group = "Windows" },
				{ "<leader>c", group = "Code / commands" },
				{ "<leader>d", group = "Debug / diff" },
				{ "<leader>f", group = "Find (Telescope)" },
				{ "<leader>x", group = "Diagnostics (Trouble)" },
				{ "<leader><leader>", group = "Navigation" },
			},
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
	},
}
