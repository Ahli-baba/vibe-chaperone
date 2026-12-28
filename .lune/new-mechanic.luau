--!strict

-- Scaffolds a new server-authoritative mechanic following the vibe-chaperone SDLC layout:
--   - src/shared/<Name>Config.luau
--   - src/shared/logic/<Name>Logic.luau
--   - tests/<Name>Logic.spec.luau
--
-- Usage:
--   lune run new-mechanic DailyReward
--   lune run new-mechanic DailyReward --dry-run
--   lune run new-mechanic --help

local fs = require("@lune/fs")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

type GeneratedFile = {
	path: string,
	content: string,
}

local function printHelp()
	terminal.info(
		"vibe-chaperone new-mechanic — scaffold a config, pure logic module, and unit tests."
	)
	print("")
	print("Usage:")
	print("  lune run new-mechanic <PascalCaseName>            Create the 3 starter files")
	print("  lune run new-mechanic <PascalCaseName> --dry-run  Preview files without writing")
	print("  lune run new-mechanic --help                      Show this help message")
	print("")
	print("Examples:")
	print("  lune run new-mechanic DailyReward")
	print("  lune run new-mechanic QuestSystem --dry-run")
end

local function isValidMechanicName(name: string): boolean
	return string.match(name, "^[A-Z][A-Za-z0-9]*$") ~= nil
end

local function ensureParentDir(filePath: string)
	local parts = string.split(filePath, "/")
	if #parts <= 1 then
		return
	end
	local current = ""
	for i = 1, #parts - 1 do
		current = if current == "" then parts[i] else current .. "/" .. parts[i]
		if not fs.isDir(current) then
			fs.writeDir(current)
		end
	end
end

local function buildFiles(name: string): { GeneratedFile }
	local configPath = string.format("src/shared/%sConfig.luau", name)
	local logicPath = string.format("src/shared/logic/%sLogic.luau", name)
	local specPath = string.format("tests/%sLogic.spec.luau", name)

	local configContent = table.concat({
		"--!strict",
		"",
		string.format("-- Shared tuning values for %s.", name),
		"-- Keep prices, cooldowns, and limits here so the server has one source of truth.",
		"",
		string.format("local %sConfig = {}", name),
		"",
		string.format("%sConfig.DEFAULT_REWARD = 10", name),
		string.format("%sConfig.COOLDOWN_SECONDS = 1", name),
		"",
		string.format("return %sConfig", name),
		"",
	}, "\n")

	local logicContent = table.concat({
		"--!strict",
		"",
		string.format("-- Pure Luau rules for %s.", name),
		"-- Never call game:GetService, touch workspace, or call Instance.new here",
		"-- so Lune can unit-test this module outside Roblox Studio.",
		"",
		string.format("export type %sResult = {", name),
		"\tok: boolean,",
		"\treason: string,",
		"\tnewTotal: number,",
		"}",
		"",
		string.format("local %sLogic = {}", name),
		"",
		"local function isWholeNonNegative(value: unknown): boolean",
		'\tif type(value) ~= "number" then',
		"\t\treturn false",
		"\tend",
		"\tlocal num = value :: number",
		"\treturn num == num and num >= 0 and num < math.huge and math.floor(num) == num",
		"end",
		"",
		string.format(
			"function %sLogic.evaluate(amount: unknown, currentTotal: unknown): %sResult",
			name,
			name
		),
		"\tlocal safeTotal = if isWholeNonNegative(currentTotal) then currentTotal :: number else 0",
		"",
		"\tif not isWholeNonNegative(currentTotal) then",
		"\t\treturn {",
		"\t\t\tok = false,",
		'\t\t\treason = "Current total must be a finite whole number of 0 or more.",',
		"\t\t\tnewTotal = safeTotal,",
		"\t\t}",
		"\tend",
		"",
		"\tif not isWholeNonNegative(amount) or (amount :: number) < 1 then",
		"\t\treturn {",
		"\t\t\tok = false,",
		'\t\t\treason = "Amount must be a finite whole number of at least 1.",',
		"\t\t\tnewTotal = safeTotal,",
		"\t\t}",
		"\tend",
		"",
		"\tlocal newTotal = safeTotal + (amount :: number)",
		"\tif newTotal >= math.huge then",
		"\t\treturn {",
		"\t\t\tok = false,",
		'\t\t\treason = "Result exceeds finite number range.",',
		"\t\t\tnewTotal = safeTotal,",
		"\t\t}",
		"\tend",
		"",
		"\treturn {",
		"\t\tok = true,",
		'\t\treason = "Approved.",',
		"\t\tnewTotal = newTotal,",
		"\t}",
		"end",
		"",
		string.format("return %sLogic", name),
		"",
	}, "\n")

	local specContent = table.concat({
		"--!strict",
		"",
		string.format("-- Pure-Lune unit tests for %sLogic and %sConfig.", name, name),
		"",
		string.format('local %sConfig = require("../src/shared/%sConfig")', name, name),
		string.format('local %sLogic = require("../src/shared/logic/%sLogic")', name, name),
		"",
		"type TestCase = {",
		"\tname: string,",
		"\tfn: () -> (),",
		"}",
		"",
		"local function expectEqual<T>(actual: T, expected: T, message: string)",
		"\tif actual ~= expected then",
		"\t\terror(",
		'\t\t\tstring.format("%s (expected %s, got %s)", message, tostring(expected), tostring(actual)),',
		"\t\t\t2",
		"\t\t)",
		"\tend",
		"end",
		"",
		"local function expectTrue(value: boolean, message: string)",
		"\tif value ~= true then",
		'\t\terror(string.format("%s (expected true, got %s)", message, tostring(value)), 2)',
		"\tend",
		"end",
		"",
		"local function expectFalse(value: boolean, message: string)",
		"\tif value ~= false then",
		'\t\terror(string.format("%s (expected false, got %s)", message, tostring(value)), 2)',
		"\tend",
		"end",
		"",
		"local tests: { TestCase } = {",
		"\t{",
		'\t\tname = "adds a valid whole amount to the current total",',
		"\t\tfn = function()",
		string.format(
			"\t\t\tlocal result = %sLogic.evaluate(%sConfig.DEFAULT_REWARD, 5)",
			name,
			name
		),
		'\t\t\texpectTrue(result.ok, "valid evaluation should succeed")',
		string.format(
			'\t\t\texpectEqual(result.newTotal, 5 + %sConfig.DEFAULT_REWARD, "newTotal")',
			name
		),
		"\t\tend,",
		"\t},",
		"\t{",
		'\t\tname = "rejects NaN, math.huge, negative, zero, decimal, and non-number amounts",',
		"\t\tfn = function()",
		string.format('\t\t\texpectFalse(%sLogic.evaluate(0 / 0, 10).ok, "NaN amount")', name),
		string.format(
			'\t\t\texpectFalse(%sLogic.evaluate(math.huge, 10).ok, "math.huge amount")',
			name
		),
		string.format('\t\t\texpectFalse(%sLogic.evaluate(-1, 10).ok, "negative amount")', name),
		string.format('\t\t\texpectFalse(%sLogic.evaluate(0, 10).ok, "zero amount")', name),
		string.format('\t\t\texpectFalse(%sLogic.evaluate(1.5, 10).ok, "decimal amount")', name),
		string.format('\t\t\texpectFalse(%sLogic.evaluate("5", 10).ok, "string amount")', name),
		"\t\tend,",
		"\t},",
		"\t{",
		'\t\tname = "rejects invalid current totals without leaking NaN",',
		"\t\tfn = function()",
		string.format("\t\t\tlocal result = %sLogic.evaluate(1, 0 / 0)", name),
		'\t\t\texpectFalse(result.ok, "NaN total must fail")',
		'\t\t\texpectEqual(result.newTotal, 0, "NaN must not leak")',
		"\t\tend,",
		"\t},",
		"}",
		"",
		"return tests",
		"",
	}, "\n")

	return {
		{ path = configPath, content = configContent },
		{ path = logicPath, content = logicContent },
		{ path = specPath, content = specContent },
	}
end

-- Parse CLI arguments
local mechanicName: string? = nil
local dryRun = false
local showHelp = false

for _, arg in process.args do
	if arg == "--help" or arg == "-h" then
		showHelp = true
	elseif arg == "--dry-run" then
		dryRun = true
	elseif string.sub(arg, 1, 1) == "-" then
		terminal.fail("Unknown option", arg)
		terminal.hint({ "Run 'lune run new-mechanic --help' to see available options." })
		process.exit(1)
	elseif mechanicName == nil then
		mechanicName = arg
	else
		terminal.fail("Unexpected extra argument", arg)
		terminal.hint({ "Provide only one PascalCase mechanic name, e.g. DailyReward." })
		process.exit(1)
	end
end

if showHelp then
	printHelp()
	process.exit(0)
end

if mechanicName == nil or not isValidMechanicName(mechanicName) then
	terminal.fail("Invalid or missing mechanic name", mechanicName or "(none)")
	terminal.hint({
		"Use PascalCase letters and numbers starting with a capital letter.",
		"Example: lune run new-mechanic DailyReward",
	})
	process.exit(1)
end

local name = mechanicName :: string
local files = buildFiles(name)

terminal.info(
	if dryRun
		then string.format("Dry run: previewing files for mechanic '%s'...", name)
		else string.format("Scaffolding mechanic '%s'...", name)
)
terminal.header("New Mechanic Scaffold")

-- Refuse to overwrite any existing file
local conflicts: { string } = {}
for _, file in files do
	if fs.isFile(file.path) then
		table.insert(conflicts, file.path)
	end
end

if #conflicts > 0 then
	terminal.fail("Refusing to overwrite existing file(s)")
	terminal.hint(conflicts)
	process.exit(1)
end

local paths: { string } = {}
for _, file in files do
	table.insert(paths, file.path)
	if dryRun then
		terminal.info("[DRY RUN] Would create " .. file.path)
	else
		ensureParentDir(file.path)
		fs.writeFile(file.path, file.content)
		terminal.pass("Created " .. file.path)
	end
end

if not dryRun then
	local fmtResult = terminal.runCommand("stylua", paths)
	if fmtResult.ok then
		terminal.pass("Formatted generated files with stylua")
	else
		terminal.warn("Could not run stylua automatically — run 'stylua src tests'")
	end
end

print("")
if dryRun then
	terminal.info("Dry run finished. No files were created.")
else
	terminal.info(string.format("Done! '%s' scaffold is ready.", name))
	terminal.hint({
		"Next (Phase 4): add any remotes in src/shared/Remotes.luau.",
		string.format(
			"Create src/server/%sService.server.luau and thin src/client/%sController.client.luau.",
			name,
			name
		),
		"Run 'lune run check' to confirm all 7 guardrail gates pass.",
	})
end

process.exit(0)
