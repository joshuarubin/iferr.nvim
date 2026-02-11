--[[
iferr.nvim - Blink.cmp Adapter
Provides the 'ie' snippet as a blink.cmp completion source.
Usage in lua/plugins/completion.lua:
	local iferr = require("iferr.adapters.blink")
	opts.sources.providers.iferr = {
		name = "iferr",
		module = "iferr.adapters.blink",
	}
	opts.keymap["<cr>"] = { "accept", iferr.expand, "fallback" }
--]]

local iferr = {}

---Create new blink.cmp source instance
---@param opts? table
---@return table source
iferr.new = function(opts)
	opts = opts or {}
	local self = setmetatable({}, { __index = iferr })
	self.get_filetype = opts.get_filetype or function()
		return vim.bo.filetype
	end
	return self
end

---Get completions for blink.cmp
---Only provides 'ie' snippet in Go files
---@param context table blink.cmp context
---@param callback function
function iferr:get_completions(context, callback)
	local filetype = self.get_filetype(context)
	if filetype ~= "go" then
		return callback()
	end

	local items = {
		{
			kind = require("blink.cmp.types").CompletionItemKind.Snippet,
			label = "ie",
			insertTextFormat = vim.lsp.protocol.InsertTextFormat.Snippet,
			insertText = "ie", -- Placeholder, will be replaced on resolve
			description = "if err != nil with intelligent return values",
		},
	}

	callback({
		is_incomplete_forward = false,
		is_incomplete_backward = false,
		items = items,
	})
end

---Resolve completion item with actual snippet body
---@param item table
---@param callback function
function iferr:resolve(item, callback)
	if item.label ~= "ie" then
		return callback(item)
	end

	-- Generate snippet using core API
	local core = require("iferr")
	local body = core.generate()

	local resolved_item = vim.deepcopy(item)
	resolved_item.insertText = body
	resolved_item.detail = "if err != nil { ... }"
	resolved_item.documentation = {
		kind = "markdown",
		value = "Intelligent Go error handling with treesitter-powered return values",
	}

	callback(resolved_item)
end

---Expand snippet after completion acceptance
---Used in keymap: opts.keymap["<cr>"] = { "accept", iferr.expand, "fallback" }
---@param cmp? table blink.cmp instance (passed by keymap) or custom context
---@return boolean success
function iferr.expand(cmp)
	-- When called from blink keymap, cmp is the blink instance
	-- Extract window and buffer, defaulting to current window/buffer
	local window = 0
	local bufnr = vim.api.nvim_get_current_buf()

	-- If called with a custom context table that has window/bufnr, use those
	if cmp and type(cmp) == "table" then
		window = cmp.window or window
		bufnr = cmp.bufnr or bufnr
	end

	-- Get cursor position (1-indexed row, 0-indexed col)
	local row, col = unpack(vim.api.nvim_win_get_cursor(window))

	-- Get current line text
	local line = vim.api.nvim_buf_get_lines(bufnr, row - 1, row, false)[1] or ""

	-- Check if "ie" appears right before cursor
	local trigger = "ie"
	local start_col = col - #trigger
	if start_col < 0 or line:sub(start_col + 1, col) ~= trigger then
		return false
	end

	-- Generate snippet body using position before "ie" for treesitter context
	local core = require("iferr")
	local body = core.generate({
		bufnr = bufnr,
		cursor = { line = row - 1, col = start_col }, -- Position before "ie"
	})

	-- Schedule removal of trigger and snippet expansion after keymap processing completes
	vim.schedule(function()
		-- Re-check that the trigger is still there (in case user typed more)
		local current_line = vim.api.nvim_buf_get_lines(bufnr, row - 1, row, false)[1] or ""
		if current_line:sub(start_col + 1, col) == trigger then
			vim.api.nvim_buf_set_text(bufnr, row - 1, start_col, row - 1, col, {})
			vim.snippet.expand(body)
		end
	end)

	return true
end

return iferr
