local python_root_files = {
	"pyproject.toml",
	"setup.py",
	"setup.cfg",
	"requirements.txt",
	"Pipfile",
}

local function from_python_venv(command)
	return function(_, ctx)
		local root = vim.fs.root(ctx.dirname, python_root_files)
		if root then
			local local_command = vim.fs.joinpath(root, ".venv", "bin", command)
			if vim.fn.executable(local_command) == 1 then
				return local_command
			end
		end

		return command
	end
end

return {
	"stevearc/conform.nvim",
	lazy = false,
	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({ async = true })
			end,
			desc = "Format buffer",
		},
	},
	opts = {
		formatters = {
			ruff_format = {
				command = from_python_venv("ruff"),
			},
			docformatter = {
				command = from_python_venv("docformatter"),
			},
			dart_format = {
				command = "fvm",
				args = { "dart", "format", "$FILENAME" },
				stdin = false,
			},
			rubocop = {
				command = "mise",
				args = {
					"exec",
					"--",
					"bundle",
					"exec",
					"rubocop",
					"--autocorrect",
					"--stdin",
					"$FILENAME",
					"--stderr",
					"--format",
					"quiet",
				},
				stdin = true,
				exit_codes = { 0, 1 },
			},
		},
		formatters_by_ft = {
			lua = { "stylua" },
			dart = { "dart_format" },
			ruby = { "rubocop" },
			go = { "goimports" },
			python = { "ruff_format", "docformatter" },
			typescriptreact = { "biome-check" },
			typescript = { "biome-check" },
			javascriptreact = { "biome-check" },
			javascript = { "biome-check" },
			yaml = { "prettierd" },
			jsonc = { "biome-check" },
			json = { "biome-check" },
			json5 = { "prettierd" },
		},
		format_on_save = { timeout_ms = 5000 },
	},
}
