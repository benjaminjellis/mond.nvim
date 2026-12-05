# mond.nvim

Neovim support for [Mond](https://github.com/benjaminjellis/mond).
One plugin provides `.mond` file detection, syntax highlighting, comments, and
language-server setup through `bahn lsp`. No `nvim-treesitter` or `nvim-lspconfig`
dependency is required.

## Install

Requirements: **Neovim 0.11+**, a C compiler (`cc`), and
[Bahn](https://benjaminjellis.github.io/mond/installation.html) for language-server
features. The parser builds automatically the first time you open a Mond file.
No Node.js or Tree-sitter CLI is needed to use the plugin. Parser compilation is
supported on Linux and macOS.

With lazy.nvim:

```lua
{
  "benjaminjellis/mond.nvim",
  lazy = false,
  main = "mond",
  opts = {},
}
```

With another plugin manager, enable recursive submodule checkout, add this
repository to your runtime path and call:

```lua
require("mond").setup()
```

The plugin caches its compiled parser under `stdpath("data")/mond/parser`.
A changed parser source creates a new cache entry after updating the plugin.
Restart Neovim after updates so its loaded parser and queries stay in sync.

## Options

```lua
require("mond").setup({
  compiler = "cc",
  lsp = {
    cmd = { "bahn", "lsp" },
    root_markers = { "mond.toml", ".git" },
    -- Other vim.lsp.config options, such as capabilities or on_attach, go here.
  },
})
```

Use `lsp = false` if you only want highlighting or manage the language server
elsewhere. If Bahn is missing, highlighting still works and the plugin reports
how to enable the language server. Run `:checkhealth mond` to inspect setup.

The plugin uses your theme's standard Tree-sitter highlight groups and Neovim's
LSP defaults. It does not replace your keymaps or enable format-on-save.

## Migrating a manual setup

Remove the old Mond `FileType` autocmd and `nvim-lspconfig` server entry. Remove
manually copied `queries/mond` files from your Neovim config so they do not mask
the plugin's queries. The old `mond.so` in `nvim-treesitter/parser` is unnecessary;
the plugin explicitly loads its own cached parser. Restart Neovim after migrating.

If you use Blink, retain this completion preference to prevent inserting `()`
after function names in Mond's prefix syntax:

```lua
{
  "saghen/blink.cmp",
  opts = {
    completion = {
      accept = {
        auto_brackets = {
          override_brackets_for_filetypes = { mond = { "", "" } },
        },
      },
    },
  },
}
```

## Development

The grammar, generated parser, and queries live in the Git submodule
`vendor/tree-sitter-mond`. `queries/mond` links to its queries, so there is one
source of truth. Clone with `git clone --recurse-submodules`, or run
`git submodule update --init --recursive` after cloning. Ensure your plugin
manager fetches submodules (lazy.nvim does by default).

Update the grammar in its own repository, push that commit, then update and
commit the submodule pointer here. Run grammar checks from the submodule:

```sh
cd vendor/tree-sitter-mond
npm ci
npm run generate
npm test
```

Run the Neovim regression test with isolated data directories:

```sh
XDG_DATA_HOME="$(mktemp -d)" XDG_STATE_HOME="$(mktemp -d)" \
  nvim --headless -u NONE -i NONE -l tests/nvim.lua
```

To test a real language-server connection as well, set `MOND_TEST_BAHN` to your
Bahn executable and run `tests/lsp.lua` with the same Neovim command. CI runs the
parser and highlighting tests on Neovim 0.11.5 and stable.
