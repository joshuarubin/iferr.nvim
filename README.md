# iferr.nvim

Intelligent Go error handling snippets for Neovim with treesitter-powered return value detection.

## Features

- 🎯 **Smart Return Values**: Automatically detects your function's return signature and generates appropriate zero values
- 🔧 **Zero Dependencies**: Uses only native Neovim APIs (requires Neovim 0.10+)
- ⚡ **Multiple Adapters**: Works standalone or integrates with your favorite completion engine
- 🌳 **Treesitter-Powered**: Analyzes your code structure for accurate snippet generation

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "joshuarubin/iferr.nvim",
  ft = "go",
  config = function()
    -- Choose one of the adapters below
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "joshuarubin/iferr.nvim",
  ft = "go",
  config = function()
    -- Choose one of the adapters below
  end,
}
```

### Using Neovim's built-in package manager

```bash
mkdir -p ~/.config/nvim/pack/plugins/start
cd ~/.config/nvim/pack/plugins/start
git clone https://github.com/joshuarubin/iferr.nvim
```

## Usage

iferr.nvim provides three adapters depending on your workflow. Choose the one that fits your setup:

### 1. Native Adapter (Keymap-based)

The simplest setup - no completion engine required. Press `<C-e>` in insert mode to expand the snippet.

```lua
require("iferr.adapters.native").setup({
  keymap = "<C-e>", -- Optional, defaults to <C-e>
})
```

Or manually set up the keymap in your `after/ftplugin/go.lua`:

```lua
vim.keymap.set("i", "<C-e>", function()
  require("iferr").expand()
end, { buffer = true, desc = "Expand iferr snippet" })
```

### 2. blink.cmp Adapter

Integrates with [blink.cmp](https://github.com/Saghen/blink.cmp) to provide the `ie` snippet in completion menus.

```lua
-- In your blink.cmp configuration
local iferr = require("iferr.adapters.blink")

require("blink.cmp").setup({
  sources = {
    providers = {
      iferr = {
        name = "iferr",
        module = "iferr.adapters.blink",
      },
      -- your other sources...
    },
  },
  keymap = {
    ["<CR>"] = { "accept", iferr.expand, "fallback" },
    -- your other keymaps...
  },
})
```

Type `ie` and accept the completion to expand the snippet.

### 3. nvim-cmp Adapter

Integrates with [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) to provide the `ie` snippet in completion menus.

```lua
local cmp = require("cmp")

-- Register the source
cmp.register_source("iferr", require("iferr.adapters.cmp").new())

-- Add to your sources
cmp.setup({
  sources = cmp.config.sources({
    { name = "iferr" },
    -- your other sources...
  }),
})
```

Type `ie` and accept the completion to expand the snippet.

## How it Works

iferr.nvim uses treesitter to analyze your Go code and intelligently generate error handling snippets. When you trigger the snippet, it:

1. Finds the enclosing function (function declaration, method, or function literal)
2. Analyzes the function's return signature
3. Generates appropriate zero values for each return type
4. Creates an `if err != nil` block with the correct return statement

### Example

Given this function:

```go
func ProcessData(id string) (*Result, error) {
  data, err := fetchData(id)
  // Cursor here, trigger snippet
}
```

Typing `ie` and expanding will generate:

```go
func ProcessData(id string) (*Result, error) {
  data, err := fetchData(id)
  if err != nil {
    return nil, err
  }
}
```

### Supported Return Types

- Pointers (`*Type`) → `nil`
- Slices (`[]Type`) → `nil`
- Maps → `nil`
- Interfaces (`interface{}`, `any`) → `nil`
- Booleans → `false`
- Strings → `""`
- Numeric types (int, float, etc.) → `0`
- Error → `err`

## Requirements

- Neovim 0.10 or later
- Treesitter parser for Go installed:
  ```vim
  :TSInstall go
  ```

## API

### Core Functions

```lua
local iferr = require("iferr")

-- Generate snippet body (without expanding)
local snippet_body = iferr.generate({
  bufnr = vim.api.nvim_get_current_buf(), -- optional
  cursor = { line = 0, col = 0 },          -- optional, 0-indexed
})

-- Expand snippet at current cursor position
iferr.expand()
```

## Comparison with Other Tools

Unlike [iferr](https://github.com/koron/iferr) (the original Go CLI tool), iferr.nvim:

- Works directly in Neovim without external dependencies
- Provides real-time snippet expansion as you type
- Integrates seamlessly with completion engines
- Uses treesitter for more accurate code analysis

## License

MIT

## Credits

Inspired by [koron/iferr](https://github.com/koron/iferr).
