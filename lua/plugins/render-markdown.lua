return {
	"MeanderingProgrammer/render-markdown.nvim",
	lazy = false,
	dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" }, -- if you prefer nvim-web-devicons
	---@module 'render-markdown'
	---@type render.md.UserConfig
	keys = {
		{ "<leader>rr", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle Render Markdown" },
	},
	opts = {
		latex = { enabled = false },
		anti_conceal = {
			enabled = false,
		},
		win_options = {
			wrap = {
				default = vim.o.wrap,
				rendered = false,
			},
			concealcursor = {
				rendered = "nvc",
			},
		},
	},
}
