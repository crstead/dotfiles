return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		cmd = "Telescope",
		opts = {
			defaults = {
				file_ignore_patterns = {
					"node_modules/",
					"%.git/",
					"%.venv/",
					"venv/",
					"dist/",
					"build/",
					"target/",
					"%.next/",
					"%.nuxt/",
					"coverage/",
					"__pycache__/",
				},
			},
			pickers = {
				find_files = {
					hidden = true,
					follow = true,
				},
				lsp_references = {
					theme = "dropdown",
					previewer = false,
					jump_type = "never",
					include_current_line = true,
					include_declaration = true,
					file_ignore_patterns = {},
					entry_maker = function(item)
						local entry = require("telescope.make_entry").gen_from_quickfix()(item)
						local display = entry.display
						entry.display = function(self, picker)
							local text, highlights = display(self)
							local current_file = vim.api.nvim_buf_get_name(picker.original_bufnr)
							if self.filename == current_file then
								return text, { { { 0, #text }, "Visual" } }
							end
							return text, highlights
						end
						return entry
					end,
				},
			},
		},
		keys = {
			{ "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
			{ "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Search project text" },
			{ "<leader>fw", "<cmd>Telescope grep_string<CR>", desc = "Search word under cursor" },
			{ "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find buffers" },
			{ "<leader>fo", "<cmd>Telescope oldfiles<CR>", desc = "Find recent files" },
			{ "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Find help" },
			{ "<leader>fr", "<cmd>Telescope resume<CR>", desc = "Resume last search" },
		},
	},
}
