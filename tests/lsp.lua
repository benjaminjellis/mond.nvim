vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd("filetype on")
local project = vim.fn.stdpath("data") .. "/mond-lsp-test"
vim.fn.mkdir(project .. "/src", "p")
vim.fn.writefile(
	{ "[package]", 'name = "editor_test"', 'version = "0.1.0"', "[dependencies]" },
	project .. "/mond.toml"
)
vim.fn.writefile({ "(let main {} 42)" }, project .. "/src/main.mond")
require("mond").setup({ lsp = { cmd = { assert(vim.env.MOND_TEST_BAHN), "lsp" } } })
vim.cmd("edit " .. vim.fn.fnameescape(project .. "/src/main.mond"))
assert(
	vim.wait(10000, function()
		local clients = vim.lsp.get_clients({ bufnr = 0, name = "mond" })
		return #clients == 1 and clients[1].initialized
	end, 20),
	"Bahn did not attach"
)
local client = vim.lsp.get_clients({ bufnr = 0, name = "mond" })[1]
assert(client.config.root_dir == project, "project root detection")
assert(client.server_capabilities.hoverProvider, "hover capability")
assert(client.server_capabilities.semanticTokensProvider, "semantic tokens capability")
require("mond").setup({ lsp = { cmd = { vim.env.MOND_TEST_BAHN, "lsp" } } })
assert(#vim.lsp.get_clients({ bufnr = 0, name = "mond" }) == 1, "no duplicate language servers")
client:stop(true)
print("Mond plugin: real Bahn LSP attachment, capabilities, root detection, and reuse passed")
vim.cmd("qa!")
