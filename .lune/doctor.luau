--!strict

-- Checks that every tool and config file needed for vibe-chaperone is ready.
-- Run with: lune run doctor

local fs = require("@lune/fs")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

type ToolCheck = {
	name: string,
	args: { string },
	fixHints: { string },
}

local REQUIRED_TOOLS: { ToolCheck } = {
	{
		name = "git",
		args = { "--version" },
		fixHints = {
			"Install Git from https://git-scm.com/downloads",
			"Close and reopen your terminal so the new command is found.",
		},
	},
	{
		name = "rokit",
		args = { "--version" },
		fixHints = {
			"Install Rokit from https://github.com/rojo-rbx/rokit#installation",
			"Close and reopen your terminal, then run: rokit install",
		},
	},
	{
		name = "rojo",
		args = { "--version" },
		fixHints = {
			"Run 'rokit install' inside this project folder.",
			"If Rokit still cannot find it, close and reopen your terminal.",
		},
	},
	{
		name = "stylua",
		args = { "--version" },
		fixHints = {
			"Run 'rokit install' inside this project folder.",
			"If Rokit still cannot find it, close and reopen your terminal.",
		},
	},
	{
		name = "selene",
		args = { "--version" },
		fixHints = {
			"Run 'rokit install' inside this project folder.",
			"If Rokit still cannot find it, close and reopen your terminal.",
		},
	},
	{
		name = "lune",
		args = { "--version" },
		fixHints = {
			"Run 'rokit install' inside this project folder.",
			"If Rokit still cannot find it, close and reopen your terminal.",
		},
	},
	{
		name = "luau-lsp",
		args = { "--version" },
		fixHints = {
			"Run 'rokit install' inside this project folder.",
			"If Rokit asks to trust JohnnyMorganz/luau-lsp, run: rokit trust JohnnyMorganz/luau-lsp",
			"Then run 'rokit install' again and reopen your terminal.",
		},
	},
}

local CONFIG_FILES: { { path: string, fixHint: string } } = {
	{
		path = "rokit.toml",
		fixHint = "Restore rokit.toml from Git so everyone uses the same tool versions.",
	},
	{
		path = "default.project.json",
		fixHint = "Restore default.project.json so Rojo knows how to map src/ into Studio.",
	},
	{
		path = "stylua.toml",
		fixHint = "Restore stylua.toml so code formatting stays consistent.",
	},
	{
		path = "selene.toml",
		fixHint = "Restore selene.toml so Roblox linting rules load properly.",
	},
	{
		path = ".luaurc",
		fixHint = "Restore .luaurc so strict Luau type checking stays enabled.",
	},
}

local passed = 0
local warned = 0
local failed = 0

terminal.info("vibe-chaperone doctor — checking your development setup...")

-- 1. Required toolchain
terminal.header("Required Toolchain")
for _, tool in REQUIRED_TOOLS do
	local result = terminal.runCommand(tool.name, tool.args)
	if result.ok then
		local version = terminal.firstLine(result.stdout)
		if version == "" then
			version = terminal.firstLine(result.stderr)
		end
		if version == "" then
			version = "installed"
		end
		terminal.pass(tool.name, version)
		passed += 1
	else
		local detail = if result.notFound
			then "not found in PATH"
			else string.format("exited with code %d", result.code)
		terminal.fail(tool.name, detail)
		terminal.hint(tool.fixHints)
		failed += 1
	end
end

-- 2. Project configuration files and Git state
terminal.header("Project Configuration")
for _, file in CONFIG_FILES do
	if fs.isFile(file.path) then
		terminal.pass(file.path, "found")
		passed += 1
	else
		terminal.fail(file.path, "missing")
		terminal.hint({ file.fixHint })
		failed += 1
	end
end

if fs.isDir(".git") or fs.isFile(".git") then
	terminal.pass(".git repository", "initialized")
	passed += 1
else
	terminal.warn(".git repository", "not initialized")
	terminal.hint({
		'Run "git init -b main" to start tracking your code in Git.',
	})
	warned += 1
end

-- 3. Optional tools
terminal.header("Optional Tools")
local ghResult = terminal.runCommand("gh", { "--version" })
if ghResult.ok then
	local version = terminal.firstLine(ghResult.stdout)
	if version == "" then
		version = "installed"
	end
	terminal.pass("gh (GitHub CLI)", version)
	passed += 1
else
	terminal.warn("gh (GitHub CLI)", "not installed")
	terminal.hint({
		"GitHub CLI is optional. It is only needed if you want to open PRs from the terminal.",
		"Install from https://cli.github.com if you want to use it later.",
	})
	warned += 1
end

terminal.summary(passed, warned, failed)

if failed == 0 then
	print("")
	terminal.info("Everything looks healthy! You are ready to build.")
	process.exit(0)
else
	print("")
	terminal.info("Fix the [FAIL] items above, then run 'lune run doctor' again.")
	process.exit(1)
end
