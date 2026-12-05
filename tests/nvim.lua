local root = vim.fn.getcwd()
vim.opt.runtimepath:prepend(root)
vim.cmd("filetype on")
vim.cmd("runtime ftdetect/mond.lua")
vim.cmd("edit " .. vim.fn.fnameescape(root .. "/vendor/tree-sitter-mond/test/corpus/command.txt"))
local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
local source = {}
for index = 5, #lines do
	if lines[index] == "---" then
		break
	end
	source[#source + 1] = lines[index]
end
vim.cmd("enew")
vim.api.nvim_buf_set_name(0, "/tmp/mond-plugin-test.mond")
vim.api.nvim_buf_set_lines(0, 0, -1, false, source)
vim.cmd("filetype detect")
assert(vim.bo.filetype == "mond", "filetype detection")
require("mond").setup({ lsp = false })
assert(vim.bo.commentstring == ";; %s", "comment configuration")
assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "highlighter attached")
local tree = vim.treesitter.get_parser(0, "mond"):parse()[1]
assert(not tree:root():has_error(), "command fixture parses")
local query = assert(vim.treesitter.query.get("mond", "highlights"))
local keyword_count = 0
for id, node in query:iter_captures(tree:root(), 0) do
	local text = vim.treesitter.get_node_text(node, 0)
	if text == "pub" or text == "let" or text == "extern" then
		assert(query.captures[id]:match("^keyword"), "declaration keyword misclassified: " .. text)
		keyword_count = keyword_count + 1
	end
end
assert(keyword_count == 9, "all declaration keywords captured")
local paths = vim.fn.glob(vim.fn.stdpath("data") .. "/mond/parser/*.so", false, true)
assert(#paths == 1, "one cached parser")
local modified = vim.uv.fs_stat(paths[1]).mtime
require("mond").setup({ compiler = "nonexistent-compiler", lsp = false })
assert(vim.deep_equal(modified, vim.uv.fs_stat(paths[1]).mtime), "cached parser reused")
assert(#vim.api.nvim_get_autocmds({ group = "Mond" }) == 1, "setup is idempotent")
vim.cmd("enew!")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "(let main {} 42)" })
vim.bo.filetype = "mond"
assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "new buffers attach")
print("Mond plugin: filetype, highlighting, keyword captures, parser cache, and repeated setup passed")
vim.cmd("qa!")
