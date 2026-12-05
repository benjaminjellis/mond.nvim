local M = {}
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))))

local grammar = root .. "/vendor/tree-sitter-mond"

local function parser_path(compiler)
	if not vim.uv.fs_stat(grammar .. "/src/parser.c") then
		error("Tree-sitter submodule is missing; run git submodule update --init --recursive in " .. root)
	end
	local source = table.concat(vim.fn.readfile(grammar .. "/src/parser.c"), "\n")
	local header = table.concat(vim.fn.readfile(grammar .. "/src/tree_sitter/parser.h"), "\n")
	local digest = vim.fn.sha256(source .. header):sub(1, 16)
	local directory = vim.fn.stdpath("data") .. "/mond/parser"
	local path = directory .. "/" .. digest .. ".so"
	if vim.uv.fs_stat(path) then
		return path
	end
	if vim.fn.executable(compiler) ~= 1 then
		error("parser build needs a C compiler; install cc or set compiler in setup()")
	end
	vim.fn.mkdir(directory, "p")
	local temporary = path .. "." .. vim.fn.getpid() .. ".tmp"
	local result = vim.system({
		compiler,
		"-shared",
		"-fPIC",
		"-O2",
		"-I",
		grammar .. "/src",
		grammar .. "/src/parser.c",
		"-o",
		temporary,
	}, { text = true }):wait()
	if result.code ~= 0 then
		vim.fn.delete(temporary)
		error("parser build failed:\n" .. (result.stderr or ""))
	end
	local ok, err = vim.uv.fs_rename(temporary, path)
	if not ok then
		vim.fn.delete(temporary)
		error(err)
	end
	return path
end

--- Enable Mond highlighting and the Bahn language server.
--- @param opts? {compiler?: string, lsp?: false|table}
function M.setup(opts)
	opts = opts or {}
	if vim.fn.has("nvim-0.11") ~= 1 then
		error("Mond requires Neovim 0.11 or later")
	end
	vim.filetype.add({ extension = { mond = "mond" } })
	local group = vim.api.nvim_create_augroup("Mond", { clear = true })
	local parser_ready = false
	local function attach(buf)
		vim.bo[buf].commentstring = ";; %s"
		local ok, err = pcall(function()
			if not parser_ready then
				local loaded, load_err = vim.treesitter.language.add("mond", {
					path = parser_path(opts.compiler or "cc"),
				})
				assert(loaded, load_err)
				parser_ready = true
			end
			vim.treesitter.start(buf, "mond")
		end)
		if not ok then
			vim.notify_once("Mond: " .. tostring(err), vim.log.levels.ERROR)
		end
	end
	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = "mond",
		callback = function(event)
			attach(event.buf)
		end,
	})
	if opts.lsp ~= false then
		local config = vim.tbl_deep_extend("force", {
			cmd = { "bahn", "lsp" },
			filetypes = { "mond" },
			root_markers = { "mond.toml", ".git" },
		}, opts.lsp or {})
		vim.lsp.config("mond", config)
		if type(config.cmd) ~= "table" or vim.fn.executable(config.cmd[1]) == 1 then
			vim.lsp.enable("mond")
		else
			vim.notify_once("Mond: install Bahn or set lsp.cmd to enable language-server features", vim.log.levels.WARN)
		end
	else
		vim.lsp.enable("mond", false)
	end
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "mond" then
			attach(buf)
		end
	end
end

return M
