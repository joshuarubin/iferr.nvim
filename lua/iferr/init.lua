--[[
iferr.nvim - Intelligent Go Error Handling Snippets
Core API for generating if-err snippets with treesitter-powered return value detection.
Zero dependencies - uses only native vim.snippet API (Neovim 0.10+).
Optional adapters available for completion engines (blink.cmp, nvim-cmp).
--]]

local M = {}

---Generate if err snippet body using treesitter analysis
---@param opts? {bufnr?: number, cursor?: {line: number, col: number}}
---@return string snippet_body The generated snippet text
function M.generate(opts)
	opts = opts or {}

	local ctx = {
		bufnr = opts.bufnr or vim.api.nvim_get_current_buf(),
		cursor = opts.cursor
			or {
				line = vim.api.nvim_win_get_cursor(0)[1] - 1, -- Convert to 0-indexed
				col = vim.api.nvim_win_get_cursor(0)[2],
			},
	}

	local go = require("iferr.go")
	local return_stmt = go.return_values(ctx)

	if return_stmt == "" then
		return_stmt = "return err"
	end

	return string.format("if err != nil {\n\t%s\n}$0", return_stmt)
end

---Expand snippet using native vim.snippet API
---Reads context from current cursor position
---@return boolean success Whether expansion succeeded
function M.expand()
	local body = M.generate()
	vim.snippet.expand(body)
	return true
end

---Optional setup function for configuration (currently unused)
---@param opts? table Configuration options
function M.setup(opts)
	opts = opts or {}
	-- Reserved for future configuration options
end

return M
