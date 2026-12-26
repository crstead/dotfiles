local function highlight_current_file(generator)
	return function(entry, opts)
		-- Get the standard display without recursively applying this override.
		local display_opts = vim.tbl_extend("force", opts, { entry_index = {} })
		local make_entry = require("telescope.make_entry")[generator](display_opts)
		local display = make_entry(entry.value).display
		local current_file = vim.api.nvim_buf_get_name(opts.bufnr)
		return function(self)
			local text, highlights = display(self)
			local path = self.path or self.filename
			if vim.fs.normalize(path) == vim.fs.normalize(current_file) then
				return text, { { { 0, #text }, "Visual" } }
			end
			return text, highlights
		end, true
	end
end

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
				grep_string = {
					entry_index = { display = highlight_current_file("gen_from_vimgrep") },
				},
				lsp_references = {
					theme = "dropdown",
					previewer = false,
					jump_type = "never",
					include_current_line = true,
					include_declaration = true,
					file_ignore_patterns = {},
					entry_index = { display = highlight_current_file("gen_from_quickfix") },
				},
			},
		},
		keys = {
			{ "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
			{ "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Search project text" },
			{ "<leader>fw", "<cmd>Telescope grep_string<CR>", desc = "Search word under cursor" },
			{ "<leader>fw", "<cmd>Telescope grep_string<CR>", mode = "x", desc = "Search selected text" },
			{ "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Find buffers" },
			{ "<leader>fo", "<cmd>Telescope oldfiles<CR>", desc = "Find recent files" },
			{ "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Find help" },
			{ "<leader>fr", "<cmd>Telescope resume<CR>", desc = "Resume last search" },
		},
	},
}
