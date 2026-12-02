return {
	"neovim/nvim-lspconfig",
	dependencies = {
		{ "williamboman/mason.nvim", config = true },
	},
	config = function()
		vim.filetype.add({
			extension = {
				gotmpl = "gotmpl",
			},
		})

		local capabilities = require("cmp_nvim_lsp").default_capabilities()

		local servers = {
			lua_ls = {
				settings = {
					Lua = {
						runtime = {
							version = "LuaJIT",
						},
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							library = {
								vim.fn.expand("$HOME/.local/share/nvim/lazy"),
								vim.env.VIMRUNTIME,
							},

							checkThirdParty = false,
						},
						telemetry = { enable = false },
					},
				},
			},
			gopls = {},
			tsc = {},
			biome = {},
			basedpyright = {
				cmd = function(dispatchers, config)
					local root = config and config.root_dir
					local command = "basedpyright-langserver"

					if root then
						local local_command = vim.fs.joinpath(root, ".venv", "bin", command)
						if vim.fn.executable(local_command) == 1 then
							command = local_command
						end
					end

					return vim.lsp.rpc.start({ command, "--stdio" }, dispatchers, root and { cwd = root } or nil)
				end,
				before_init = function(_, config)
					local root = config.root_dir
					if not root then
						return
					end

					local python = root .. "/.venv/bin/python"
					if vim.fn.executable(python) == 1 then
						config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
							python = { pythonPath = python },
						})
					end
				end,
				settings = {
					basedpyright = {
						analysis = {
							diagnosticMode = "workspace",
						},
					},
				},
			},
			ruby_lsp = {
				cmd = function(dispatchers, config)
					local root = config and config.root_dir
					return vim.lsp.rpc.start(
						{ "mise", "exec", "--", "ruby-lsp" },
						dispatchers,
						root and { cwd = root } or nil
					)
				end,
				root_markers = { "Gemfile", "gems.rb" },
				workspace_required = true,
				init_options = {
					formatter = "rubocop",
				},
			},
			solidity_ls = {
				cmd = { "nomicfoundation-solidity-language-server", "--stdio" },
			},
			yamlls = {
				filetypes = { "yaml" },
				settings = {
					yaml = {
						completion = true,
						keyOrdering = false,
						format = { enable = true },
						validate = true,
						hover = true,
						schemaStore = { enable = true, url = "https://www.schemastore.org/api/json/catalog.json" },
					},
				},
			},
		}

		for name, opts in pairs(servers) do
			opts.capabilities = capabilities
			vim.lsp.config(name, opts)
			vim.lsp.enable(name)
		end

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
			callback = function(event)
				local client = vim.lsp.get_client_by_id(event.data.client_id)
				local bufnr = event.buf
				local fzf = require("fzf-lua")
				local methods = vim.lsp.protocol.Methods

				if client and client:supports_method(methods.textDocument_documentSymbol, bufnr) then
					require("nvim-navic").attach(client, bufnr)
				end

				local keymap = function(keys, func, desc, mode)
					mode = mode or "n"
					vim.keymap.set(mode, keys, func, {
						buffer = event.buf,
						silent = true,
						desc = desc,
					})
				end

				local only_symbol_kinds = function(kinds)
					local allow = {}
					for _, kind in ipairs(kinds) do
						allow[kind] = true
					end

					return function(item)
						local kind = item.kind or (item.text and item.text:match("%[(.-)%]"))
						return kind and allow[kind] or false
					end
				end

				local symbol_picker_opts = {
					child_prefix = false,
					parent_postfix = " > ",
					symbol_style = 1,
				}

				local lsp_keymaps = {
					{ "gd", methods.textDocument_definition, fzf.lsp_definitions, "Go to definition" },
					{ "gD", methods.textDocument_declaration, fzf.lsp_declarations, "Go to declarations" },
					{ "gr", methods.textDocument_references, fzf.lsp_references, "Go to references" },
					{ "gi", methods.textDocument_implementation, fzf.lsp_implementations, "Go to implementations" },
					{ "gy", methods.textDocument_typeDefinition, fzf.lsp_typedefs, "Go to type definitions" },
					{
						"gO",
						methods.textDocument_documentSymbol,
						function()
							fzf.lsp_document_symbols(symbol_picker_opts)
						end,
						"Document symbols",
					},
					{
						"<leader>sf",
						methods.textDocument_documentSymbol,
						function()
							fzf.lsp_document_symbols(vim.tbl_deep_extend("force", symbol_picker_opts, {
								regex_filter = only_symbol_kinds({ "Function", "Method" }),
							}))
						end,
						"Symbols: functions",
					},
					{
						"<leader>sv",
						methods.textDocument_documentSymbol,
						function()
							fzf.lsp_document_symbols(vim.tbl_deep_extend("force", symbol_picker_opts, {
								regex_filter = only_symbol_kinds({ "Variable", "Field", "Property", "Object" }),
							}))
						end,
						"Symbols: variables",
					},
					{
						"<leader>st",
						methods.textDocument_documentSymbol,
						function()
							fzf.lsp_document_symbols(vim.tbl_deep_extend("force", symbol_picker_opts, {
								regex_filter = only_symbol_kinds({
									"Class",
									"Struct",
									"Interface",
									"Enum",
									"TypeParameter",
								}),
							}))
						end,
						"Symbols: types",
					},
				}

				for _, mapping in ipairs(lsp_keymaps) do
					local keys, method, action, desc = unpack(mapping)
					if client and client:supports_method(method, bufnr) then
						keymap(keys, action, desc)
					end
				end
			end,
		})

		vim.diagnostic.config({
			virtual_text = true,
			signs = false,
			underline = false,
			update_in_insert = false,
			severity_sort = false,
		})
	end,
}
