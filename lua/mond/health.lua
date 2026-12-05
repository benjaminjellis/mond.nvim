local M = {}

function M.check()
	vim.health.start("Mond")
	if vim.fn.has("nvim-0.11") == 1 then
		vim.health.ok("Neovim 0.11+")
	else
		vim.health.error("Neovim 0.11 or later is required")
	end
	for _, command in ipairs({ "cc", "bahn" }) do
		if vim.fn.executable(command) == 1 then
			vim.health.ok(command .. ": " .. vim.fn.exepath(command))
		else
			vim.health.warn(command .. " is not on PATH; install it or configure a custom command in setup()")
		end
	end
	local queries = vim.api.nvim_get_runtime_file("queries/mond/highlights.scm", true)
	for _, path in ipairs(queries) do
		vim.health.info("Highlight query: " .. path)
	end
	if #queries > 1 then
		vim.health.warn(
			"Multiple Mond highlight queries found; remove old manually installed queries if highlighting differs"
		)
	end
end

return M
