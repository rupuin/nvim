return {
	{
		"sainnhe/gruvbox-material",
		lazy = false,
		priority = 1000,
		config = function()
			vim.g.gruvbox_material_float_style = "blend"
			vim.cmd.colorscheme("gruvbox-material")
		end,
	},
	{
		"f-person/auto-dark-mode.nvim",
		opts = {
			set_dark_mode = function()
				vim.o.background = "dark"
			end,
			set_light_mode = function()
				vim.o.background = "light"
			end,
		},
	},
}
