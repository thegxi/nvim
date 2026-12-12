--------------- 自维护LSP列表---------------
-- NOTE: 需要什么LSP，写入什么LSP的配置
-- NOTE: 这里的列表名称使用nvim-lspconfig的官方名称，不使用Mason的安装列表中的名称。
-- NOTE: 打开Mason后，lsp列表右侧的名称即是nvim-lspconfiog的名称。

-- vue 插件的路径: tsserver 会在 location/node_modules/<插件名> 下查找插件,
-- 而 @vue/typescript-plugin 随 vue-language-server (Mason包) 一起安装,
-- 根据 npm 安装布局不同, 插件可能被提升到包根目录, 也可能嵌套在 @vue/language-server 下
local function vue_typescript_plugin_location()
	local vue_ls_root = vim.fn.stdpath("data") .. "/mason/packages/vue-language-server"
	local candidates = {
		vue_ls_root, -- npm 提升布局
		vue_ls_root .. "/node_modules/@vue/language-server", -- 嵌套布局
	}
	for _, dir in ipairs(candidates) do
		if vim.uv.fs_stat(dir .. "/node_modules/@vue/typescript-plugin") then
			return dir
		end
	end
	-- Mason 尚未安装 vue-language-server 时回退到默认路径,
	-- 插件缺失只会影响 .vue 文件的 TS 支持, 不影响普通 ts/js 文件
	return vue_ls_root
end

local servers = {
	-- C/Cpp
	clangd = {},
	-- Rust
	["rust_analyzer"] = {
		settings = {
			["rust-analyzer"] = {
				check = {
					command = "clippy",
					onSave = true,
				},
				inlayHints = {
					enable = true,
					typeHints = { enable = true },
					parameterHints = { enable = true },
					chainingHints = { enable = true },
				},
			},
		},
	},
	-- Lua
	["lua_ls"] = {
		settings = {
			Lua = {
				runtime = {
					version = "LuaJIT",
					-- path = vim.split(package.path, ";"),
				},
				diagnostics = {
					globals = { "vim" },
				},
				codeLens = {
					enable = true,
				},
				workspace = {
					checkThirdParty = false,
					library = { vim.env.VIMRUNTIME },
				},
				hint = {
					enable = true,
					setType = false,
					paramType = true,
					paramName = "Disable",
					semicolon = "Disable",
					arrayIndex = "Disable",
				},
			},
		},
	},
	-- Python
	basedpyright = {
		settings = {
			python = {
				analysis = {
					typeCheckingMode = "standard", -- 或 standard/basic
					autoSearchPaths = true,
					useLibraryCodeForTypes = true,
					diagnosticMode = "workspace", -- 控制诊断范围
				},
			},
		},
	},
	ruff = {},

	-- Web
	html = {},
	cssls = {},
	["emmet_ls"] = {},
	tailwindcss = {},
	-- JS/TS
	["ts_ls"] = {
		-- 加入 vue 文件类型: vue_ls 采用混合模式, 只负责 .vue 中的 CSS/HTML 部分,
		-- <script> 中的 TS 请求由 vue_ls 转发给同一 buffer 上的 ts_ls 处理,
		-- 因此 ts_ls 必须同时 attach 到 vue 文件, 否则 .vue 里无法跳转函数/属性
		filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
		-- 让 tsserver 认识 .vue 文件 (全局插件), 否则 didOpen 会报
		-- "Unexpected resource", .vue 的 <script> 内跳转也会失效
		init_options = {
			plugins = {
				{
					name = "@vue/typescript-plugin",
					location = vue_typescript_plugin_location(),
					languages = { "vue" },
				},
			},
		},
		settings = {
			typescript = {
				inlayHints = {
					includeInlayParameterNameHints = "all",
					includeInlayParameterNameHintsWhenArgumentMatchesName = false,
					includeInlayFunctionParameterTypeHints = true,
					includeInlayVariableTypeHints = false,
					includeInlayPropertyDeclarationTypeHints = false,
					includeInlayFunctionLikeReturnTypeHints = true,
					includeInlayEnumMemberValueHints = false,
				},
			},
		},
	},
	-- Vue
	vue_ls = {},
	marksman = {},
	yamlls = {
		settings = {
			yaml = {
				schemaStore = {
					enable = true,
					url = "https://www.schemastore.org/api/json/catalog.json",
				},
				validate = true,
				completion = true,
				hover = true,
				format = {
					enable = false,
				},
				-- 防止大文件卡死
				maxItemsComputed = 5000,
			},
		},
	},
	-- typst
	tinymist = {},
	-- Nix
	-- ["nil_ls"] = {},
	-- Go
	-- gopls = {},
	-- Bash
	-- bashls = {},
	-- Zig
	-- zls = {},
	-- C#
	-- omnisharp = {},
	-- java
	-- jdtls={},
}

return servers
