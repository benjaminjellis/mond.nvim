vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd("enew")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "(let main {} 42)" })
vim.bo.filetype = "mond"
local notices = {}
vim.notify_once = function(message)
	notices[#notices + 1] = message
end
require("mond").setup({ compiler = "mond-missing-compiler", lsp = { cmd = { "mond-missing-bahn", "lsp" } } })
assert(#notices == 2, "missing tools produce actionable messages")
assert(notices[1]:find("install Bahn"), "Bahn installation guidance")
assert(notices[2]:find("C compiler"), "compiler installation guidance")
assert(vim.bo.commentstring == ";; %s", "filetype features survive missing tools")
require("mond").setup({ lsp = false })
assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "retry after configuring compiler")
print("Mond plugin: missing-tool diagnostics and recovery passed")
vim.cmd("qa!")
