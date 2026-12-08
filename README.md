# math.nvim

Find and insert Unicode math symbols in any editable Neovim buffer. Each of the 97 catalog entries has a one- or two-key query that selects it first. Open the picker, type a query and press Enter.

## Install with LazyVim

Save this lazy.nvim spec as `~/.config/nvim/lua/plugins/math-symbols.lua`:

```lua
return {
  {
    "ppp16bit/math.nvim",
    main = "math_symbols",
    lazy = false,
    opts = {},
  },
}
```

Restart Neovim, open an editable buffer and run `:MathSymbols`. Type `ne` and press Enter to insert ≠.

The picker uses a native floating window, requires Neovim 0.10+ and has no external dependencies. The catalog covers Greek, Logic, Arrows, Sets, Relations, Operators, Calculus, Type Theory and Number Sets.

## Local development

To load a local checkout, replace `"ppp16bit/math.nvim",` in the spec above with `dir = vim.fn.expand("~/Projects/math.nvim"),` and adjust the path to your checkout.

## Configuration

The lazy.nvim spec above calls setup with the defaults. To configure the plugin manually:

```lua
require("math_symbols").setup({
  keymap = "<C-g>m",
  window = { width = 56, height = 12, border = "single" },
})
```

Calling `setup()` without arguments also works. Set `keymap = false` to disable the shortcut. Use `:MathSymbols` or `require("math_symbols").open()` to open the picker directly. Window dimensions are measured in screen cells and capped to fit the editor.

## Keys

| Keys | Action |
| --- | --- |
| Ctrl+g then m | Open in Normal or Insert mode |
| Ctrl+n or Down | Select next |
| Ctrl+p or Up | Select previous |
| Ctrl+u | Clear query |
| Enter | Insert selection |
| Esc | Cancel |

In Normal mode, Enter inserts before the character under the cursor. In Insert mode, typing resumes immediately after the inserted symbol.

## Search

| Query | First match |
| --- | --- |
| l, lmb | λ |
| f, e | ∀, ∃ respectively |
| a, b | α, β respectively |
| s, p | Σ, Π respectively |
| n, nn | ℕ |
| ne | ≠ |
| ar, -> | → |
| <=, >= | ≤, ≥ respectively |
| sqrt | √ |
| lra | ↔ (left right arrow) |
| Λ | Λ (capital lambda) |

A single letter matches the start of a word in a name or alias. For example, `l` finds lambda, left arrow and capital lambda. Longer queries also use substring, subsequence and category matching.

Exact symbols, aliases and names take priority, followed by prefixes, word initials, individual word prefixes, substrings, subsequences and categories. Catalog order breaks ties and determines the initial list for an empty query. Names and aliases ignore case. Literal symbols retain case.

## Run tests

From the repository root:

```sh
nvim --clean --headless -l tests/search.lua
nvim --clean --headless -l tests/picker.lua
```
