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

---Get previous word under cursor
---@param context table
---@return string|nil trigger
local function get_prev_word(context)
	local window = context.window or 0

	local row, col = unpack(vim.api.nvim_win_get_cursor(window))
	if col == 0 then
		return nil
	end

	-- Move cursor back one char so it's on the word
	vim.api.nvim_win_set_cursor(window, { row, col - 1 })
	local word = vim.fn.expand("<cWORD>")
	vim.api.nvim_win_set_cursor(window, { row, col })

	return word
end

---Expand snippet after completion acceptance
---Used in keymap: opts.keymap["<cr>"] = { "accept", iferr.expand, "fallback" }
---@param context? table
---@return boolean success
function iferr.expand(context)
	context = context or {}
	context.window = context.window or 0
	context.bufnr = context.bufnr or vim.api.nvim_get_current_buf()

	local trigger = get_prev_word(context)
	if not trigger or trigger ~= "ie" then
		return false
	end

	-- Store cursor position (1-indexed row, 0-indexed col from nvim_win_get_cursor)
	local row, col = unpack(vim.api.nvim_win_get_cursor(context.window))

	-- Generate snippet body
	local core = require("iferr")
	local body = core.generate({
		bufnr = context.bufnr,
		cursor = { line = row - 1, col = col }, -- Convert to 0-indexed for treesitter
	})

	-- Remove trigger and expand snippet
	local start_col = math.max(col - #trigger, 0)
	vim.schedule(function()
		vim.api.nvim_buf_set_text(context.bufnr, row - 1, start_col, row - 1, col, {})
		vim.snippet.expand(body)
	end)

	return true
end

return iferr
