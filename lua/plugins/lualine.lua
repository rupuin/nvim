return {
	"nvim-lualine/lualine.nvim",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	event = "VeryLazy",
	enabled = true,
	opts = function()
		local navic = require("nvim-navic")
		return {
			options = {
				globalstatus = true,
				section_separators = { left = "", right = "" },
			},
			sections = {
				lualine_b = { "diff", "diagnostics" },
				lualine_c = {
					{
						"filename",
						path = 1,
						cond = function()
							return vim.bo.filetype ~= "oil"
						end,
					},
					{
						function()
							local dir = require("oil").get_current_dir()
							return dir and vim.fn.fnamemodify(dir, ":.") or ""
						end,
						cond = function()
							return vim.bo.filetype == "oil"
						end,
					},
					{
						function()
							return navic.get_location()
						end,
						cond = function()
							return navic.is_available()
						end,
					},
				},
				lualine_x = {
					{
						function()
							local reg = vim.fn.reg_recording()
							return " recording to " .. reg
						end,
						color = { fg = "#ff9e64" },
						cond = function()
							return vim.fn.reg_recording() ~= ""
						end,
					},
				},
			},
		}
	end,
}
