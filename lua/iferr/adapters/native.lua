--[[
iferr.nvim - Native Adapter
Direct keymap-based expansion without any completion engine.
Usage: Add to after/ftplugin/go.lua:
	vim.keymap.set("i", "<C-e>", function()
		require("iferr").expand()
	end, { buffer = true, desc = "Expand iferr snippet" })
--]]

local M = {}

---Setup keymap for native expansion
---@param opts? {keymap?: string}
function M.setup(opts)
	opts = opts or {}
	local keymap = opts.keymap or "<C-e>"

	vim.api.nvim_create_autocmd("FileType", {
		pattern = "go",
		callback = function()
			vim.keymap.set("i", keymap, function()
				require("iferr").expand()
			end, { buffer = true, desc = "Expand iferr snippet" })
		end,
	})
end

return M
