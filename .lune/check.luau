--!strict

-- Runs all 7 automated guardrail gates for vibe-chaperone.
-- Run with: lune run check

local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

local GLOBAL_TYPES_DIR = ".luau-lsp"
local GLOBAL_TYPES_PATH = ".luau-lsp/globalTypes.d.luau"
local GLOBAL_TYPES_URL =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau"
local SOURCEMAP_PATH = "sourcemap.json"
local BUILD_OUTPUT_PATH = "build.rbxl"

local IGNORED_DIRS: { [string]: boolean } = {
	[".git"] = true,
	[".luau-lsp"] = true,
	["node_modules"] = true,
}

local passed = 0
local warned = 0
local failed = 0

local function formatCommandError(result: terminal.CommandResult): { string }
	local combined = terminal.trim(result.stderr)
	if combined == "" then
		combined = terminal.trim(result.stdout)
	end
	if combined == "" then
		return {}
	end
	local lines: { string } = {}
	local normalized = string.gsub(combined, "\r\n", "\n")
	for line in string.gmatch(normalized .. "\n", "([^\n]*)\n") do
		if line ~= "" then
			table.insert(lines, line)
		end
	end
	return lines
end

local function printErrorLines(lines: { string })
	local maxLines = math.min(#lines, 20)
	for i = 1, maxLines do
		print("       | " .. lines[i])
	end
	if #lines > maxLines then
		print(string.format("       | ... (%d more lines)", #lines - maxLines))
	end
end

local function collectFiles(root: string, out: { string }, skipIgnored: boolean)
	if not fs.isDir(root) then
		return
	end
	local entries = fs.readDir(root)
	table.sort(entries)
	for _, entry in entries do
		local fullPath = if root == "." then entry else root .. "/" .. entry
		if fs.isDir(fullPath) then
			if not (skipIgnored and IGNORED_DIRS[entry]) then
				collectFiles(fullPath, out, skipIgnored)
			end
		elseif fs.isFile(fullPath) then
			table.insert(out, fullPath)
		end
	end
end

local function endsWith(text: string, suffix: string): boolean
	if #suffix > #text then
		return false
	end
	return string.sub(text, -#suffix) == suffix
end

local function stripLuauComments(source: string): string
	-- Remove block comments (--[[ ... ]]) first, then single-line comments (-- ...).
	local withoutBlock = string.gsub(source, "%-%-%[(=*)%[.-%]%1%]", "")
	local withoutLine = string.gsub(withoutBlock, "%-%-[^\n]*", "")
	return withoutLine
end

local function getFirstLine(source: string): string
	-- Strip optional UTF-8 BOM if an editor added one.
	local cleaned = source
	if string.sub(cleaned, 1, 3) == "\239\187\191" then
		cleaned = string.sub(cleaned, 4)
	end
	local line = string.match(cleaned, "^([^\r\n]*)")
	return line or ""
end

local function ensureGlobalTypes(): (boolean, string?)
	if fs.isFile(GLOBAL_TYPES_PATH) then
		return true, nil
	end

	if not fs.isDir(GLOBAL_TYPES_DIR) then
		fs.writeDir(GLOBAL_TYPES_DIR)
	end

	terminal.info("Downloading Roblox type definitions (cached in .luau-lsp/)...")
	local ok, responseOrErr = pcall(function()
		return net.request({
			url = GLOBAL_TYPES_URL,
			method = "GET",
		})
	end)

	if not ok then
		return false, tostring(responseOrErr)
	end

	local response = responseOrErr :: net.FetchResponse
	if not response.ok or #response.body == 0 then
		return false,
			string.format("HTTP %d while downloading Roblox type definitions", response.statusCode)
	end

	fs.writeFile(GLOBAL_TYPES_PATH, response.body)
	return true, nil
end

terminal.info("vibe-chaperone check — running 7 automated guardrail gates...")
terminal.header("Guardrail Gates")

-- Gate 1: Code formatting (stylua)
do
	local result = terminal.runCommand("stylua", { "--check", "src", "tests", ".lune" })
	if result.ok then
		terminal.pass("Gate 1: Code formatting (stylua)")
		passed += 1
	else
		terminal.fail("Gate 1: Code formatting (stylua)")
		printErrorLines(formatCommandError(result))
		terminal.hint({
			"Run 'stylua src tests .lune' to format everything automatically.",
		})
		failed += 1
	end
end

-- Gate 2: Roblox linter (selene, scoped to src/ and tests/)
do
	local result = terminal.runCommand("selene", { "src", "tests" })
	if result.ok then
		terminal.pass("Gate 2: Roblox linter (selene)")
		passed += 1
	else
		terminal.fail("Gate 2: Roblox linter (selene)")
		printErrorLines(formatCommandError(result))
		terminal.hint({
			"Fix the Selene lint warnings or errors shown above.",
		})
		failed += 1
	end
end

-- Gate 3: Strict type checking (rojo sourcemap + luau-lsp analyze)
do
	local sourcemapResult =
		terminal.runCommand("rojo", { "sourcemap", "default.project.json", "-o", SOURCEMAP_PATH })
	if not sourcemapResult.ok then
		terminal.fail("Gate 3: Strict type checking (luau-lsp)", "rojo sourcemap failed")
		printErrorLines(formatCommandError(sourcemapResult))
		terminal.hint({
			"Fix default.project.json so Rojo can generate sourcemap.json.",
		})
		failed += 1
	else
		local typesOk, typesErr = ensureGlobalTypes()
		if not typesOk then
			terminal.fail(
				"Gate 3: Strict type checking (luau-lsp)",
				"could not load type definitions"
			)
			terminal.hint({
				"Reason: " .. (typesErr or "unknown error"),
				"Check your internet connection once so globalTypes.d.luau can be cached at "
					.. GLOBAL_TYPES_PATH
					.. ".",
			})
			failed += 1
		else
			local analyzeResult = terminal.runCommand("luau-lsp", {
				"analyze",
				"--platform=roblox",
				"--sourcemap=" .. SOURCEMAP_PATH,
				"--definitions=" .. GLOBAL_TYPES_PATH,
				"src",
			})
			if analyzeResult.ok then
				terminal.pass("Gate 3: Strict type checking (luau-lsp)")
				passed += 1
			else
				terminal.fail("Gate 3: Strict type checking (luau-lsp)")
				printErrorLines(formatCommandError(analyzeResult))
				terminal.hint({
					"Fix the Luau type errors reported above (check --!strict annotations).",
				})
				failed += 1
			end
		end
	end
end

-- Gate 4: Architectural guardrails
do
	local violations: { string } = {}

	-- 4a: Pure-logic boundary (no game:GetService in src/shared/logic/)
	local logicFiles: { string } = {}
	collectFiles("src/shared/logic", logicFiles, true)
	for _, path in logicFiles do
		if endsWith(path, ".luau") then
			local content = fs.readFile(path)
			local codeOnly = stripLuauComments(content)
			if string.find(codeOnly, "game:GetService", 1, true) then
				table.insert(
					violations,
					path
						.. " calls game:GetService — keep src/shared/logic/ pure Luau so it can be unit-tested in Lune."
				)
			end
		end
	end

	-- 4b: --!strict header required on every .luau file in src/, tests/, and .lune/
	local luauFiles: { string } = {}
	collectFiles("src", luauFiles, true)
	collectFiles("tests", luauFiles, true)
	collectFiles(".lune", luauFiles, true)
	for _, path in luauFiles do
		if endsWith(path, ".luau") then
			local content = fs.readFile(path)
			if getFirstLine(content) ~= "--!strict" then
				table.insert(violations, path .. " is missing '--!strict' on line 1.")
			end
		end
	end

	-- 4c: No binary/XML Roblox Studio place files (.rbxl / .rbxlx) in the repo
	local workspaceFiles: { string } = {}
	collectFiles(".", workspaceFiles, true)
	for _, path in workspaceFiles do
		if endsWith(path, ".rbxl") or endsWith(path, ".rbxlx") then
			table.insert(
				violations,
				path
					.. " should not be stored in the repo — build places on demand with 'rojo build'."
			)
		end
	end

	if #violations == 0 then
		terminal.pass("Gate 4: Architectural guardrails")
		passed += 1
	else
		terminal.fail(
			"Gate 4: Architectural guardrails",
			string.format("%d violation(s)", #violations)
		)
		terminal.hint(violations)
		failed += 1
	end
end

-- Gate 5: AI rules sync check (auto-enables once PR 4 adds .lune/sync-ai.luau)
do
	if fs.isFile(".lune/sync-ai.luau") then
		local result = terminal.runCommand("lune", { "run", "sync-ai", "--check" })
		if result.ok then
			terminal.pass("Gate 5: AI rules sync (sync-ai --check)")
			passed += 1
		else
			terminal.fail("Gate 5: AI rules sync (sync-ai --check)")
			printErrorLines(formatCommandError(result))
			terminal.hint({
				"Run 'lune run sync-ai' to regenerate AI instruction files from .ai/.",
			})
			failed += 1
		end
	else
		terminal.warn(
			"Gate 5: AI rules sync",
			"skipped — .lune/sync-ai.luau will be added in PR 4"
		)
		warned += 1
	end
end

-- Gate 6: Unit tests (lune run test)
do
	local result = terminal.runCommand("lune", { "run", "test" })
	if result.ok then
		terminal.pass("Gate 6: Unit tests (lune run test)")
		passed += 1
	else
		terminal.fail("Gate 6: Unit tests (lune run test)")
		printErrorLines(formatCommandError(result))
		terminal.hint({
			"Run 'lune run test' to see the failing unit test details.",
		})
		failed += 1
	end
end

-- Gate 7: Rojo build (clean up temporary output file afterward)
do
	local result = terminal.runCommand("rojo", { "build", "-o", BUILD_OUTPUT_PATH })
	if fs.isFile(BUILD_OUTPUT_PATH) then
		fs.removeFile(BUILD_OUTPUT_PATH)
	end
	if result.ok then
		terminal.pass("Gate 7: Rojo build")
		passed += 1
	else
		terminal.fail("Gate 7: Rojo build")
		printErrorLines(formatCommandError(result))
		terminal.hint({
			"Check default.project.json and your src/ folder structure.",
		})
		failed += 1
	end
end

terminal.summary(passed, warned, failed)

if failed == 0 then
	print("")
	terminal.info("All active guardrail gates passed!")
	process.exit(0)
else
	print("")
	terminal.info("Fix the [FAIL] gate(s) above, then run 'lune run check' again.")
	process.exit(1)
end
