local function refresh_loaded_files()
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].buftype == "" then
			vim.cmd(("checktime %d"):format(bufnr))
		end
	end
end

local function picker(name)
	return function()
		refresh_loaded_files()
		require("fzf-lua")[name]()
	end
end

local function open_parent_directory(selected, opts)
	if not selected[1] then
		return
	end

	local entry = require("fzf-lua.path").entry_to_file(selected[1], opts)
	local filepath = entry.path or entry.bufname
	if not filepath then
		return
	end

	if vim.startswith(filepath, "file://") then
		filepath = vim.uri_to_fname(filepath)
	end

	filepath = vim.fs.abspath(filepath)
	local stat = vim.uv.fs_stat(filepath)
	local directory = stat and stat.type == "directory" and filepath or vim.fs.dirname(filepath)
	require("oil").open(directory)
end

return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = function(_, opts)
		local fzf = require("fzf-lua")
		local config = fzf.config

		config.defaults.keymap.fzf["ctrl-u"] = "half-page-up"
		config.defaults.keymap.fzf["ctrl-d"] = "half-page-down"
		config.defaults.keymap.fzf["ctrl-f"] = "preview-page-down"
		config.defaults.keymap.fzf["ctrl-b"] = "preview-page-up"
		config.defaults.keymap.builtin["<c-f>"] = "preview-page-down"
		config.defaults.keymap.builtin["<c-b>"] = "preview-page-up"
		config.defaults.keymap.builtin["<c-l>"] = "select_split"

		opts.actions = opts.actions or {}
		opts.actions.files = opts.actions.files or {}
		if opts.actions.files[1] == nil then
			opts.actions.files[1] = true
		end
		opts.actions.files["ctrl-o"] = open_parent_directory

		opts.files = opts.files or {}
		opts.files.cwd_prompt = false
		opts.lsp = opts.lsp or {}
		opts.lsp.trim_entry = true
		return opts
	end,
	config = function(_, opts)
		local fzf = require("fzf-lua")
		fzf.setup(opts)
	end,
	keys = {
		{ "<leader><leader>", picker("files"), desc = "Find Files" },
		{ "<leader>/", picker("live_grep"), desc = "Grep" },
		{ "<leader>,", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
		{ "<leader>fr", "<cmd>FzfLua oldfiles<cr>", desc = "Recent Files" },
		{ "<leader>sm", "<cmd>FzfLua marks<cr>", desc = "Marks" },
	},
}
