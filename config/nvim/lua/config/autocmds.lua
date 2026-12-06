-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

-- sudo then write
vim.cmd([[
	cabbrev w!! w !sudo tee % >/dev/null
	cnoremap w!! w !sudo tee % >/dev/null
]])

vim.api.nvim_create_user_command("Format", function(input)
	vim.lsp.buf.format()
end, { desc = "format this buffer" })

-- Disable automatic commenting on newline
vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
	pattern = "*",
	callback = function()
		-- vim.opt_local.formatoptions:remove("c")
		vim.opt_local.formatoptions:remove("r")
		vim.opt_local.formatoptions:remove("o")
	end,
})

-- Disable copilot upgrade message
local _select = vim.ui.select
function vim.ui.select(items, opts, on_choice)
	if
		opts
		and opts.prompt
		and type(opts.prompt) == "string"
		and string.match(opts.prompt, [[^You've reached.*limit.*Upgrade.*$]]) -- ...
	then
		vim.notify("Copilot: " .. opts.prompt, vim.log.levels.ERROR) --you can also delete this notify
		vim.cmd("Copilot disable")
	else
		return _select(items, opts, on_choice)
	end
end

-- start vim with copilot disabled by default
-- vim.cmd("silent! Copilot disable")

-- 禁用特定文件类型的拼写检查
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "gitcommit", "text", "help" },
	callback = function()
		vim.opt_local.spell = false
	end,
})

-- agent 更改后自动检测更新
local group = vim.api.nvim_create_augroup("AgentFileSync", { clear = true })

vim.api.nvim_create_autocmd({
	"FocusGained",
	"BufEnter",
	"CursorHold",
	"TermLeave",
}, {
	group = group,
	callback = function()
		local buf = vim.api.nvim_get_current_buf()

		-- 只检查普通文件
		if vim.bo[buf].buftype ~= "" then
			return
		end

		-- 本地有未保存修改时，不自动覆盖
		if vim.bo[buf].modified then
			return
		end

		-- 检查磁盘变化并自动更新当前 Buffer
		vim.cmd("checktime " .. buf)
	end,
})
