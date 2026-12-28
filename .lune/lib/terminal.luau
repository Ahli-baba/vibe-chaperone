--!strict

-- Shared terminal formatting and command-running helper for .lune scripts.
-- Keeps output consistent, readable, and beginner-friendly across tools.

local process = require("@lune/process")
local stdio = require("@lune/stdio")

export type CommandResult = {
	ok: boolean,
	code: number,
	stdout: string,
	stderr: string,
	notFound: boolean,
}

export type RunOptions = {
	cwd: string?,
}

local Terminal = {}

local function colorize(text: string, color: stdio.Color, bold: boolean?): string
	local prefix = stdio.color(color)
	if bold then
		prefix = stdio.style("bold") .. prefix
	end
	return prefix .. text .. stdio.color("reset") .. stdio.style("reset")
end

local function dim(text: string): string
	return stdio.style("dim") .. text .. stdio.style("reset")
end

function Terminal.trim(text: string): string
	local trimmed = string.gsub(text, "^%s+", "")
	trimmed = string.gsub(trimmed, "%s+$", "")
	return trimmed
end

function Terminal.firstLine(text: string): string
	local normalized = string.gsub(text, "\r\n", "\n")
	local line = string.match(normalized, "^([^\n]*)")
	return Terminal.trim(line or "")
end

function Terminal.header(title: string)
	local divider = string.rep("-", math.max(#title, 24))
	print("")
	print(colorize(title, "cyan", true))
	print(dim(divider))
end

function Terminal.pass(label: string, detail: string?)
	local line = colorize("[PASS]", "green", true) .. " " .. label
	if detail and detail ~= "" then
		line = line .. " " .. dim("(" .. detail .. ")")
	end
	print(line)
end

function Terminal.warn(label: string, detail: string?)
	local line = colorize("[WARN]", "yellow", true) .. " " .. label
	if detail and detail ~= "" then
		line = line .. " " .. dim("(" .. detail .. ")")
	end
	print(line)
end

function Terminal.fail(label: string, detail: string?)
	local line = colorize("[FAIL]", "red", true) .. " " .. label
	if detail and detail ~= "" then
		line = line .. " " .. dim("(" .. detail .. ")")
	end
	print(line)
end

function Terminal.info(message: string)
	print(message)
end

function Terminal.hint(lines: { string })
	for _, line in lines do
		print("       -> " .. line)
	end
end

function Terminal.runCommand(program: string, args: { string }, options: RunOptions?): CommandResult
	local execOptions: process.ExecOptions? = nil
	if options and options.cwd then
		execOptions = {
			cwd = options.cwd,
		}
	end

	local success, rawResult = pcall(function()
		return process.exec(program, args, execOptions)
	end)

	if not success then
		return {
			ok = false,
			code = -1,
			stdout = "",
			stderr = tostring(rawResult),
			notFound = true,
		}
	end

	local result = rawResult :: process.ExecResult
	return {
		ok = result.ok,
		code = result.code,
		stdout = result.stdout,
		stderr = result.stderr,
		notFound = false,
	}
end

function Terminal.summary(passed: number, warned: number, failed: number)
	print("")
	local divider = string.rep("=", 44)
	print(dim(divider))
	local summaryText = string.format(
		"Summary: %s, %s, %s",
		colorize(string.format("%d passed", passed), "green", true),
		colorize(
			string.format("%d warnings", warned),
			if warned > 0 then "yellow" else "white",
			true
		),
		colorize(string.format("%d failed", failed), if failed > 0 then "red" else "white", true)
	)
	print(summaryText)
	print(dim(divider))
end

return Terminal
