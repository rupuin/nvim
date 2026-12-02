return {
	"folke/noice.nvim",
	event = "VeryLazy",
	opts = {
		messages = {
			enabled = true,
		},
		popupmenu = {
			enabled = true,
		},
		presets = {
			lsp_doc_border = true,
		},
		views = {
			hover = {
				border = {
					style = "single",
				},
			},
		},
	},
	config = function(_, opts)
		-- Some language servers return HTML inside Markdown documentation (e.g. AWS SDK JSDoc).
		-- Convert common tags to Markdown before Noice renders hover/signature documentation.
		-- Leave fenced code blocks untouched; this is not a full HTML parser.
		local formatter = require("noice.lsp.format")
		local original = formatter.format_markdown

		formatter.format_markdown = function(contents)
			local lines = original(contents)
			local in_code_block = false

			for i, line in ipairs(lines) do
				if line:match("^%s*```") then
					in_code_block = not in_code_block
				elseif not in_code_block then
					lines[i] = line:gsub("<p>", "")
						:gsub("</p>", "\n\n")
						:gsub("</?code>", "`")
						:gsub("<br%s*/?>", "\n")
						:gsub("</?strong>", "**")
						:gsub("</?b>", "**")
						:gsub("</?em>", "*")
						:gsub("</?i>", "*")
						:gsub("</?del>", "~~")
						:gsub("</?s>", "~~")
						:gsub("<a%s+href=[\"'](.-)[\"']%s*>(.-)</a>", "[%2](%1)")
						:gsub("</?ul>", "\n")
						:gsub("<li>", "- ")
						:gsub("</li>", "\n")
						:gsub("<hr%s*/?>", "\n\n---\n\n")
				end
			end

			return vim.split(table.concat(lines, "\n"), "\n")
		end

		require("noice").setup(opts)
	end,
	dependencies = {
		-- if you lazy-load any plugin below, make sure to add proper `module="..."` entries
		"MunifTanjim/nui.nvim",
		-- OPTIONAL:
		--   `nvim-notify` is only needed, if you want to use the notification view.
		--   If not available, we use `mini` as the fallback
		-- "rcarriga/nvim-notify",
	},
}
