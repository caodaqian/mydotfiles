return {
	-- {
	-- 	"folke/sidekick.nvim",
	-- 	keys = {
	-- 		{
	-- 			"<M-/>",
	-- 			function()
	-- 				require("sidekick.cli").toggle()
	-- 			end,
	-- 			desc = "Sidekick Toggle",
	-- 			mode = { "n", "t", "i", "x" },
	-- 		},
	-- 	},
	-- 	opts = {
	-- 		copilot = {
	-- 			status = {
	-- 				level = vim.log.levels.OFF,
	-- 			},
	-- 		},
	-- 	},
	-- },
	-- {
	-- 	"WorksOnMyVM/herdr-agent-bridge.nvim",
	-- 	main = "herdr_agent",
	-- 	dependencies = { "folke/sidekick.nvim" },
	-- 	lazy = false,
	-- 	opts = {
	-- 		context = { provider = "auto" }, -- auto 会自动接 sidekick
	-- 		pane = { size = 0.30 },
	-- 		keymaps = {
	-- 			toggle = "aa", -- <leader>aa 切换 Agent View / Code View
	-- 			send_this = "at", -- <leader>at 发送 {this}
	-- 			send_file = "af", -- <leader>af 发送 {file}
	-- 			send_selection = "av", -- <leader>av 发送 {selection}
	-- 			prompt = "ap", -- <leader>ap 提示词库
	-- 		},
	-- 	},
	-- },
	{
		"MomePP/herd.nvim",
		event = "VeryLazy",
		opts = {
			mode = "float",

			tools = {
				codex = { cmd = { "codex" } },
			},

			reload = true,

			win = {
				width = 0.95,
				height = 0.90,
				footer = true,
				mouse = true,
			},

			keys = {
				toggle = "<M-/>",
				send = "<leader>at",
				hide = "<M-/>",
				select = "<leader>as",
				dashboard = "<leader>aD",
			},
		},
		config = function(_, opts)
			local herd = require("herd")
			herd.setup(opts)

			-- 向当前项目的 Herdr Agent 发送文本
			-- 这里复用了 herd.nvim 的内部模块
			local function send_text(text)
				local api = require("herd.herdr")
				local target = require("herd.target")

				local agent = target.current(api.agents(), vim.fs.normalize(vim.fn.getcwd()), herd.target)

				if not agent then
					vim.notify("没有可用的 Codex Agent，请先启动", vim.log.levels.WARN)
					return
				end

				-- 发送文本但不自动提交，保留人工确认
				api.agent_send(agent.pane_id, text)

				-- 打开或聚焦浮窗，不会像 toggle 一样误隐藏
				require("herd.terminal").open(agent.name, {
					cwd = agent.cwd,
					pane = agent.pane_id,
				})
			end

			local function file_path()
				local name = vim.api.nvim_buf_get_name(0)
				if name == "" then
					vim.notify("当前不是文件 Buffer", vim.log.levels.WARN)
					return nil
				end

				if vim.bo.modified then
					vim.notify("请先保存文件，再发送路径给 Codex", vim.log.levels.WARN)
					return nil
				end

				return vim.fn.fnamemodify(name, ":.")
			end

			-- 发送当前文件
			vim.keymap.set("n", "<leader>af", function()
				local path = file_path()
				if path then
					send_text("请阅读并检查文件：" .. path)
				end
			end, { desc = "Codex: Send File" })

			-- 发送当前光标位置
			vim.keymap.set("n", "<leader>at", function()
				local path = file_path()
				if path then
					send_text(string.format("请关注 %s:%d 附近的代码", path, vim.api.nvim_win_get_cursor(0)[1]))
				end
			end, { desc = "Codex: Send Position" })

			-- Prompt 模板选择器
			local prompts = {
				{ "Explain", "解释这段代码的实现与原理" },
				{ "Fix", "检查并修复这里的问题" },
				{ "Optimize", "优化代码性能和可读性" },
				{ "Review", "Review 当前文件，指出潜在问题" },
				{ "Tests", "为当前代码补充单元测试" },
			}

			vim.keymap.set("n", "<leader>ap", function()
				local path = file_path()
				if not path then
					return
				end

				vim.ui.select(prompts, {
					prompt = "Codex Prompt",
					format_item = function(item)
						return item[1]
					end,
				}, function(item)
					if item then
						send_text(item[2] .. "\n文件：" .. path)
					end
				end)
			end, { desc = "Codex: Prompt Picker" })

			-- 发送诊断
			vim.keymap.set("n", "<leader>ad", herd.diagnostics, { desc = "Codex: Diagnostics" })

			-- 跳转 Agent 引用的文件
			vim.keymap.set("n", "<leader>aj", herd.jump, { desc = "Codex: Jump to References" })
		end,
	},
}
