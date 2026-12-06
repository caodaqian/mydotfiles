-- Place this file in ~/.config/nvim/after/plugin/.
-- In a .py buffer, use <leader>ip or :PythonPreview and save to refresh the preview.

if vim.g.vscode or vim.g.loaded_python_preview then
	return
end
vim.g.loaded_python_preview = true

local api = vim.api
local group = api.nvim_create_augroup("PythonSavePreview", { clear = true })
local namespace = api.nvim_create_namespace("PythonSavePreview")
local timeout_ms = 15000
local active

local runner = [=[
import json
import reprlib
import sys
import traceback
import types
from pathlib import Path

compact = reprlib.Repr()
compact.maxlevel = 2
compact.maxlist = compact.maxtuple = compact.maxset = compact.maxdict = 6
compact.maxstring = compact.maxother = 110

def describe(name, value):
    cls = type(value)
    family = cls.__module__.split(".", 1)[0]
    entry = {"name": name[:80], "type": cls.__name__}
    if family in {"numpy", "torch", "pandas"} and hasattr(value, "shape"):
        shape = tuple(value.shape)
        entry["shape"] = str(shape)
        if hasattr(value, "dtype"):
            entry["dtype"] = str(value.dtype)
        try:
            if family == "pandas" and cls.__name__ == "DataFrame":
                entry["value"] = value.iloc[:3, :4].to_string(index=False, max_colwidth=22)
            elif family == "pandas":
                entry["value"] = compact.repr(value[:5].tolist())
            elif not shape:
                entry["value"] = compact.repr(value.item())
            elif all(shape):
                leading = (0,) * (len(shape) - 1) + (slice(0, 5),)
                entry["value"] = compact.repr(value[leading].tolist())
            else:
                entry["value"] = "[]"
        except Exception:
            # Sparse tensors and other objects may not support the same slicing.
            pass
    elif family == "builtins":
        entry["value"] = compact.repr(value)
    return entry

def main(filename, report_path):
    module = types.ModuleType("__main__")
    module.__file__ = filename
    sys.modules["__main__"] = module
    sys.argv = [filename]
    sys.path[0] = str(Path(filename).parent)
    scope = vars(module)
    report = {"variables": [], "error": "", "omitted": 0}
    try:
        exec(compile(Path(filename).read_bytes(), filename, "exec"), scope)
    except BaseException as error:
        if not isinstance(error, SystemExit) or error.code not in (None, 0):
            tb = error.__traceback__
            report["error"] = "".join(
                traceback.format_exception(type(error), error, tb.tb_next if tb else None)
            )[:12000]

    ignored = (types.ModuleType, types.FunctionType, types.BuiltinFunctionType, type)
    variables = [
        (name, value) for name, value in scope.items()
        if isinstance(name, str) and not name.startswith("__") and not isinstance(value, ignored)
    ]
    report["omitted"] = max(0, len(variables) - 40)
    for name, value in variables[:40]:
        try:
            entry = describe(name, value)
        except Exception:
            entry = {"name": name[:80], "type": type(value).__name__}
        if "value" in entry:
            entry["value"] = entry["value"][:1000]
        report["variables"].append(entry)
    Path(report_path).write_text(json.dumps(report), encoding="utf-8")

main(*sys.argv[1:])
]=]

local function project_python(buf, filename)
	local root = vim.fs.root(buf, { { ".venv", "uv.lock" }, "pyproject.toml" })
	if root then
		local environment = vim.env.UV_PROJECT_ENVIRONMENT
		environment = environment and environment ~= "" and environment or ".venv"
		if not vim.startswith(environment, "/") then
			environment = vim.fs.joinpath(root, environment)
		end
		local python = vim.fs.joinpath(environment, "bin", "python")
		if vim.fn.executable(python) == 1 then
			return python, root
		end
		if vim.uv.fs_stat(vim.fs.joinpath(root, "uv.lock")) then
			return nil, "Project Python is missing. Run uv sync in " .. root
		end
	end

	local python = vim.fn.exepath("python3")
	if python == "" then
		python = vim.fn.exepath("python")
	end
	if python == "" then
		return nil, "Python was not found on PATH."
	end
	return python, root or vim.fs.dirname(filename)
end

local function capture()
	local chunks = {}
	local remaining = 12000
	local truncated = false
	local function receive(_, data)
		if not data or data == "" then
			return
		end
		local size = math.min(#data, remaining)
		if size > 0 then
			chunks[#chunks + 1] = data:sub(1, size)
			remaining = remaining - size
		end
		truncated = truncated or size < #data
	end
	local function result()
		return table.concat(chunks) .. (truncated and "\n… output truncated …" or "")
	end
	return receive, result
end

local function render(preview, result)
	if not api.nvim_buf_is_valid(preview.output) then
		return
	end
	local lines = {}
	local marks = {}
	local function add(text, highlight, length)
		text = text:gsub("[\r\n]", " ")
		lines[#lines + 1] = text
		if highlight then
			marks[#marks + 1] = { #lines - 1, highlight, length or #text }
		end
	end
	local function clean(text)
		return text:gsub("\27%[[%d;]*[A-Za-z]", ""):gsub("\r\n?", "\n"):gsub("[%z\1-\8\11\12\14-\31]", "")
	end
	local function section(title, text, highlight)
		if not text or text == "" then
			return
		end
		add("")
		add(title, "Title")
		for line in vim.gsplit(clean(text):gsub("\n$", ""), "\n", { plain = true }) do
			add(line, highlight)
		end
	end

	add("Python Preview  " .. vim.fs.basename(api.nvim_buf_get_name(preview.source)), "Title")
	if result.python then
		add(result.python, "Directory")
	end
	add(result.status, result.failed and "DiagnosticError" or "Comment")

	if result.report then
		add("")
		add("Variables", "Title")
		for _, variable in ipairs(result.report.variables) do
			local details = variable.type
			if variable.shape then
				details = details .. " " .. variable.shape
			end
			if variable.dtype then
				details = details .. " " .. variable.dtype
			end
			local value = variable.value and clean(variable.value)
			local label = clean(variable.name):gsub("\n", " ")
			local header = label .. "  " .. details
			if value and value:find("\n", 1, true) then
				add(header, "Identifier", #label)
				for line in vim.gsplit(value, "\n", { plain = true }) do
					add("  " .. line)
				end
			else
				add(header .. (value and (" = " .. value) or ""), "Identifier", #label)
			end
		end
		if #result.report.variables == 0 then
			add("(none)", "Comment")
		end
		if result.report.omitted > 0 then
			add(("%d more variables"):format(result.report.omitted), "Comment")
		end
		section("Exception", result.report.error, "DiagnosticError")
	end
	section("Output", result.stdout)
	section("Stderr", result.stderr, "DiagnosticWarn")

	local buf = preview.output
	vim.bo[buf].modifiable = true
	api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false
	api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
	for _, mark in ipairs(marks) do
		api.nvim_buf_set_extmark(buf, namespace, mark[1], 0, {
			end_col = mark[3],
			hl_group = mark[2],
		})
	end
end

local function stop_process(preview)
	if preview.process then
		pcall(preview.process.kill, preview.process, 9)
		preview.process = nil
	end
end

local function close_preview(wiping)
	local preview = active
	if not preview then
		return
	end
	active = nil
	stop_process(preview)
	if wiping ~= preview.output then
		if api.nvim_win_is_valid(preview.window) and api.nvim_win_get_buf(preview.window) == preview.output then
			pcall(api.nvim_win_close, preview.window, true)
		end
		if api.nvim_buf_is_valid(preview.output) then
			pcall(api.nvim_buf_delete, preview.output, { force = true })
		end
	end
end

local function run(preview)
	stop_process(preview)
	local request = {}
	preview.request = request
	local filename = api.nvim_buf_get_name(preview.source)
	local python, cwd = project_python(preview.source, filename)
	if not python then
		render(preview, { status = cwd, failed = true })
		return
	end

	local stdout, stdout_text = capture()
	local stderr, stderr_text = capture()
	local report_path = vim.fn.tempname()
	render(preview, { python = python, status = "Running…" })
	local start_time = vim.uv.hrtime()
	local ok, process = pcall(
		vim.system,
		{ python, "-u", "-c", runner, filename, report_path },
		{ cwd = cwd, timeout = timeout_ms, text = true, stdout = stdout, stderr = stderr },
		vim.schedule_wrap(function(result)
			local report
			if vim.fn.filereadable(report_path) == 1 then
				local decoded, value = pcall(function()
					return vim.json.decode(table.concat(vim.fn.readfile(report_path), "\n"))
				end)
				if decoded and type(value) == "table" and type(value.variables) == "table" then
					report = value
				end
			end
			vim.fn.delete(report_path)

			if active ~= preview or preview.request ~= request then
				return
			end
			preview.process = nil
			local failed = result.code ~= 0 or not report or report.error ~= ""
			local elapsed = (vim.uv.hrtime() - start_time) / 1e9
			local status = ("Finished in %.2fs"):format(elapsed)
			if result.code == 124 then
				status = ("Timed out after %.0fs"):format(timeout_ms / 1000)
			elseif not report then
				status = ("Python exited before producing a preview (exit %d)"):format(result.code)
			elseif failed then
				status = ("Python raised an exception after %.2fs"):format(elapsed)
			end
			render(preview, {
				python = python,
				status = status,
				failed = failed,
				report = report,
				stdout = stdout_text(),
				stderr = stderr_text(),
			})
		end)
	)
	if ok then
		preview.process = process
	else
		render(preview, { python = python, status = tostring(process), failed = true })
	end
end

local function toggle(buf)
	if active and (active.source == buf or active.output == buf) then
		close_preview()
		return
	end
	if
		vim.bo[buf].buftype ~= ""
		or vim.bo[buf].filetype ~= "python"
		or not api.nvim_buf_get_name(buf):match("%.py$")
	then
		vim.notify("Python Preview requires a .py file", vim.log.levels.WARN)
		return
	end

	close_preview()
	local output = api.nvim_create_buf(false, true)
	api.nvim_buf_set_name(output, "python-preview://" .. buf)
	vim.bo[output].bufhidden = "wipe"
	local ok, window = pcall(api.nvim_open_win, output, false, {
		win = -1,
		split = "right",
		width = math.max(8, math.floor(vim.o.columns * 0.4)),
	})
	if not ok then
		api.nvim_buf_delete(output, { force = true })
		vim.notify(tostring(window), vim.log.levels.ERROR)
		return
	end
	vim.wo[window].number = false
	vim.wo[window].relativenumber = false
	vim.wo[window].signcolumn = "no"
	vim.wo[window].wrap = true
	vim.wo[window].linebreak = true
	active = {
		source = buf,
		output = output,
		window = window,
	}
	render(active, { status = "Save the Python file to run the preview." })
end

api.nvim_create_user_command("PythonPreview", function()
	toggle(api.nvim_get_current_buf())
end, { desc = "Toggle Python preview on save" })

local function set_keymap(buf)
	vim.keymap.set("n", "<leader>ip", function()
		toggle(buf)
	end, { buffer = buf, desc = "Toggle Python preview on save" })
end

api.nvim_create_autocmd("FileType", {
	group = group,
	pattern = "python",
	callback = function(event)
		set_keymap(event.buf)
	end,
})
for _, buf in ipairs(api.nvim_list_bufs()) do
	if api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "python" then
		set_keymap(buf)
	end
end

api.nvim_create_autocmd("BufWritePost", {
	group = group,
	pattern = "*.py",
	callback = function(event)
		if active and active.source == event.buf then
			run(active)
		end
	end,
})
api.nvim_create_autocmd({ "BufUnload", "BufWipeout" }, {
	group = group,
	callback = function(event)
		if active and (active.source == event.buf or active.output == event.buf) then
			close_preview(event.buf)
		end
	end,
})
api.nvim_create_autocmd("VimLeavePre", {
	group = group,
	callback = function()
		if active then
			stop_process(active)
		end
	end,
})
