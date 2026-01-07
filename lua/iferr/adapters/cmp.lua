--[[
iferr.nvim - nvim-cmp Adapter
Provides the 'ie' snippet as an nvim-cmp completion source.
Usage:
	require('cmp').register_source('iferr', require('iferr.adapters.cmp').new())
	require('cmp').setup({
		sources = {
			{ name = 'iferr' },
		},
	})
--]]

local M = {}

---Create new nvim-cmp source
---@return table source
M.new = function()
	return setmetatable({}, { __index = M })
end

---Get source metadata
---@return table
function M:get_debug_name()
	return "iferr"
end

---Determine if source is available in current context
---@param params table
---@return boolean
function M:is_available(params)
	return vim.bo.filetype == "go"
end

---Get trigger characters (none for now)
---@return table
function M:get_trigger_characters()
	return {}
end

---Get completions
---@param params table
---@param callback function
function M:complete(params, callback)
	local items = {
		{
			label = "ie",
			kind = require("cmp.types.lsp").CompletionItemKind.Snippet,
			insertTextFormat = vim.lsp.protocol.InsertTextFormat.Snippet,
			documentation = {
				kind = "markdown",
				value = "Intelligent Go error handling with treesitter-powered return values",
			},
		},
	}
	callback({ items = items, isIncomplete = false })
end

---Resolve completion item
---@param completion_item table
---@param callback function
function M:resolve(completion_item, callback)
	if completion_item.label ~= "ie" then
		return callback(completion_item)
	end

	-- Generate snippet using core API
	local core = require("iferr")
	local body = core.generate()

	completion_item.insertText = body
	completion_item.detail = "if err != nil { ... }"

	callback(completion_item)
end

---Execute completion item (optional)
---@param completion_item table
---@param callback function
function M:execute(completion_item, callback)
	callback(completion_item)
end

return M
