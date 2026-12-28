--!strict

-- Renames the vibe-chaperone template for your own Roblox game and optionally
-- removes the starter shop demo for a clean slate.
--
-- Usage:
--   lune run init --name "My Game"
--   lune run init --name "My Game" --clean
--   lune run init --name "My Game" --dry-run
--   lune run init --help

local fs = require("@lune/fs")
local process = require("@lune/process")
local stdio = require("@lune/stdio")
local terminal = require("@self/lib/terminal")

local DEMO_FILES_TO_REMOVE: { string } = {
	"src/shared/ShopCatalog.luau",
	"src/shared/logic/PurchaseLogic.luau",
	"src/server/ShopService.server.luau",
	"src/client/ShopController.client.luau",
	"tests/PurchaseLogic.spec.luau",
}

local function printHelp()
	terminal.info("vibe-chaperone init — rename this template for your own Roblox game.")
	print("")
	print("Usage:")
	print('  lune run init --name "My Game"            Rename project and keep starter shop')
	print('  lune run init --name "My Game" --clean    Rename project and remove starter shop')
	print('  lune run init --name "My Game" --dry-run  Preview changes without editing files')
	print("  lune run init --help                      Show this help message")
	print("")
	print("Flags:")
	print("  --name <text>   New game name (prompts interactively if omitted)")
	print("  --name=<text>   Same as --name <text>")
	print("  --clean         Replace the starter shop demo with minimal blank-slate stubs")
	print("  --dry-run       Show what would change without writing or deleting files")
	print("  --help, -h      Print this help text")
end

local function escapeJsonString(text: string): string
	local escaped = string.gsub(text, "\\", "\\\\")
	escaped = string.gsub(escaped, '"', '\\"')
	return escaped
end

local function escapeLuauString(text: string): string
	local escaped = string.gsub(text, "\\", "\\\\")
	escaped = string.gsub(escaped, '"', '\\"')
	return escaped
end

local function normalizeLf(text: string): string
	local normalized = string.gsub(text, "\r\n", "\n")
	normalized = string.gsub(normalized, "\r", "\n")
	return normalized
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

local function buildReadme(gameName: string): string
	return table.concat({
		"# " .. gameName,
		"",
		"Built with **Rojo**, **Rokit**, **Lune**, and automated guardrails (initialized from `vibe-chaperone`).",
		"",
		"## Everyday commands",
		"",
		"| Command | What it does |",
		"| --- | --- |",
		"| `lune run doctor` | Checks that Git, Rokit, and all 5 toolchain binaries are ready |",
		"| `lune run check` | Runs all 7 guardrail gates (format, lint, types, architecture, AI sync, tests, build) |",
		"| `lune run test` | Runs pure-Luau unit tests inside `tests/` |",
		"| `lune run sync-ai` | Regenerates AI instruction files from `.ai/` |",
		"| `rojo serve` | Syncs `src/` live into Roblox Studio |",
		"",
		"## Where code lives",
		"",
		"- `src/shared/` — Shared configs and `Remotes.luau`",
		"- `src/shared/logic/` — Pure Luau rules and math (zero `game:GetService` calls)",
		"- `src/server/` — Server-authoritative game services",
		"- `src/client/` — Thin client controllers",
		"- `tests/` — Fast Lune unit tests (`*.spec.luau`)",
		"",
		"> Reminder: Git tracks your `src/` scripts, not Roblox Studio Workspace maps or 3D models. Save or publish your place file in Studio whenever you edit the 3D world.",
		"",
	}, "\n")
end

local function buildCleanStubs(gameName: string): { { path: string, content: string } }
	local luauName = escapeLuauString(gameName)
	return {
		{
			path = "src/shared/Config.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Shared project configuration values.",
				"",
				"local Config = {}",
				"",
				string.format('Config.GAME_NAME = "%s"', luauName),
				"",
				"return Config",
				"",
			}, "\n"),
		},
		{
			path = "src/shared/Remotes.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Central place to declare RemoteEvent and RemoteFunction names.",
				"",
				'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
				"",
				'local FOLDER_NAME = "Remotes"',
				"",
				"local Remotes = {}",
				"",
				"Remotes.FOLDER_NAME = FOLDER_NAME",
				"",
				"function Remotes.ensureFolder(): Folder",
				"\tlocal existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)",
				'\tif existing and existing:IsA("Folder") then',
				"\t\treturn existing",
				"\tend",
				'\tlocal folder = Instance.new("Folder")',
				"\tfolder.Name = FOLDER_NAME",
				"\tfolder.Parent = ReplicatedStorage",
				"\treturn folder",
				"end",
				"",
				"function Remotes.waitForFolder(): Folder",
				"\treturn ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder",
				"end",
				"",
				"return Remotes",
				"",
			}, "\n"),
		},
		{
			path = "src/shared/logic/StarterLogic.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Pure Luau helper module.",
				"-- Keep modules in src/shared/logic/ free of game:GetService so Lune can test them.",
				"",
				"local StarterLogic = {}",
				"",
				"function StarterLogic.clampNonNegative(value: unknown): number",
				'\tif type(value) ~= "number" then',
				"\t\treturn 0",
				"\tend",
				"\tlocal num = value :: number",
				"\tif num ~= num or num <= 0 or num >= math.huge then",
				"\t\treturn 0",
				"\tend",
				"\treturn num",
				"end",
				"",
				"return StarterLogic",
				"",
			}, "\n"),
		},
		{
			path = "src/server/Main.server.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Server entry point.",
				"",
				'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
				"",
				"local Shared = ReplicatedStorage.Shared",
				"local Config = require(Shared.Config)",
				"local Remotes = require(Shared.Remotes)",
				"",
				"Remotes.ensureFolder()",
				'print(string.format("[Server] %s started.", Config.GAME_NAME))',
				"",
			}, "\n"),
		},
		{
			path = "src/client/Main.client.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Client entry point.",
				"",
				'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
				"",
				'ReplicatedStorage:WaitForChild("Shared")',
				"local Shared = ReplicatedStorage.Shared",
				"local Config = require(Shared.Config)",
				"local Remotes = require(Shared.Remotes)",
				"",
				"Remotes.waitForFolder()",
				'print(string.format("[Client] %s ready.", Config.GAME_NAME))',
				"",
			}, "\n"),
		},
		{
			path = "tests/StarterLogic.spec.luau",
			content = table.concat({
				"--!strict",
				"",
				"-- Starter unit tests running in pure Lune.",
				"",
				'local StarterLogic = require("../src/shared/logic/StarterLogic")',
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
				"local tests: { TestCase } = {",
				"\t{",
				'\t\tname = "keeps finite positive numbers",',
				"\t\tfn = function()",
				'\t\t\texpectEqual(StarterLogic.clampNonNegative(42), 42, "positive number")',
				"\t\tend,",
				"\t},",
				"\t{",
				'\t\tname = "clamps zero and negative numbers to 0",',
				"\t\tfn = function()",
				'\t\t\texpectEqual(StarterLogic.clampNonNegative(0), 0, "zero")',
				'\t\t\texpectEqual(StarterLogic.clampNonNegative(-5), 0, "negative number")',
				"\t\tend,",
				"\t},",
				"\t{",
				'\t\tname = "rejects NaN, math.huge, and non-numbers",',
				"\t\tfn = function()",
				'\t\t\texpectEqual(StarterLogic.clampNonNegative(0 / 0), 0, "NaN")',
				'\t\t\texpectEqual(StarterLogic.clampNonNegative(math.huge), 0, "math.huge")',
				'\t\t\texpectEqual(StarterLogic.clampNonNegative("10"), 0, "string")',
				"\t\tend,",
				"\t},",
				"}",
				"",
				"return tests",
				"",
			}, "\n"),
		},
	}
end

-- Parse CLI arguments
local gameName: string? = nil
local cleanMode = false
local dryRun = false
local showHelp = false

local i = 1
while i <= #process.args do
	local arg = process.args[i]
	if arg == "--help" or arg == "-h" then
		showHelp = true
	elseif arg == "--clean" then
		cleanMode = true
	elseif arg == "--dry-run" then
		dryRun = true
	elseif arg == "--name" then
		i += 1
		local nextArg = process.args[i]
		if nextArg == nil then
			terminal.fail("Missing value for --name")
			terminal.hint({ 'Example: lune run init --name "Sky Obby"' })
			process.exit(1)
		end
		gameName = nextArg
	elseif string.sub(arg, 1, 7) == "--name=" then
		gameName = string.sub(arg, 8)
	else
		terminal.fail("Unknown option", arg)
		terminal.hint({ "Run 'lune run init --help' to see available options." })
		process.exit(1)
	end
	i += 1
end

if showHelp then
	printHelp()
	process.exit(0)
end

if gameName == nil then
	gameName = stdio.prompt("text", "What is your Roblox game's name?")
end

local trimmedName = terminal.trim(gameName :: string)
if trimmedName == "" or string.find(trimmedName, "[\r\n]") ~= nil then
	terminal.fail("Invalid game name")
	terminal.hint({ 'Provide a non-empty single-line name, e.g. --name "Sky Obby".' })
	process.exit(1)
end

local jsonName = escapeJsonString(trimmedName)

terminal.info(
	if dryRun
		then string.format('Dry run: previewing setup for "%s"...', trimmedName)
		else string.format('Initializing project "%s"...', trimmedName)
)
terminal.header("Project Setup")

-- 1. Update default.project.json
if not fs.isFile("default.project.json") then
	terminal.fail("default.project.json", "missing")
	terminal.hint({ "Run this command from the root of your vibe-chaperone project." })
	process.exit(1)
end

local projectContent = normalizeLf(fs.readFile("default.project.json"))
local updatedProject, nameReplacements = string.gsub(
	projectContent,
	'("name"%s*:%s*")[^"]*(")',
	function(prefix: string, suffix: string): string
		return prefix .. jsonName .. suffix
	end,
	1
)
if nameReplacements == 0 then
	terminal.fail("default.project.json", 'could not find top-level "name" field')
	process.exit(1)
end

if dryRun then
	terminal.info('[DRY RUN] Would update default.project.json name -> "' .. trimmedName .. '"')
else
	fs.writeFile("default.project.json", updatedProject)
	terminal.pass("Updated default.project.json", trimmedName)
end

-- 2. Update .ai/rules.md heading
if not fs.isFile(".ai/rules.md") then
	terminal.fail(".ai/rules.md", "missing")
	terminal.hint({ "Restore .ai/rules.md so AI instruction files can be generated." })
	process.exit(1)
end

local rulesContent = normalizeLf(fs.readFile(".ai/rules.md"))
local updatedRules, headingReplacements = string.gsub(rulesContent, "^# [^\n]+", function(): string
	return "# " .. trimmedName .. " Rules"
end, 1)
if headingReplacements == 0 then
	updatedRules = "# " .. trimmedName .. " Rules\n\n" .. rulesContent
end

if dryRun then
	terminal.info("[DRY RUN] Would update .ai/rules.md heading -> # " .. trimmedName .. " Rules")
else
	fs.writeFile(".ai/rules.md", updatedRules)
	terminal.pass("Updated .ai/rules.md")
end

-- 3. Update README.md
local newReadme = buildReadme(trimmedName)
if dryRun then
	terminal.info("[DRY RUN] Would replace README.md with a starter README for " .. trimmedName)
else
	fs.writeFile("README.md", newReadme)
	terminal.pass("Updated README.md")
end

-- 4. Optional clean mode: remove starter shop demo and install minimal stubs
if cleanMode then
	terminal.header("Clean Slate Mode")
	for _, demoPath in DEMO_FILES_TO_REMOVE do
		if fs.isFile(demoPath) then
			if dryRun then
				terminal.info("[DRY RUN] Would remove " .. demoPath)
			else
				fs.removeFile(demoPath)
				terminal.pass("Removed " .. demoPath)
			end
		end
	end

	local stubs = buildCleanStubs(trimmedName)
	for _, stub in stubs do
		if dryRun then
			terminal.info("[DRY RUN] Would write " .. stub.path)
		else
			ensureParentDir(stub.path)
			fs.writeFile(stub.path, stub.content)
			terminal.pass("Created " .. stub.path)
		end
	end

	if not dryRun then
		local fmtResult = terminal.runCommand("stylua", { "src", "tests" })
		if fmtResult.ok then
			terminal.pass("Formatted starter stubs with stylua")
		else
			terminal.warn("Could not format starter stubs with stylua")
		end
	end
end

-- 5. Re-sync AI adapters
terminal.header("AI Rule Sync")
if dryRun then
	terminal.info(
		"[DRY RUN] Would run 'lune run sync-ai' to update AGENTS.md, CLAUDE.md, Cursor, and Copilot files"
	)
else
	local syncResult = terminal.runCommand("lune", { "run", "sync-ai" })
	if not syncResult.ok then
		terminal.fail("lune run sync-ai")
		terminal.hint({
			"Run 'lune run sync-ai' manually to see what failed.",
		})
		process.exit(1)
	end
	terminal.pass("Synced AI instruction files")
end

print("")
if dryRun then
	terminal.info("Dry run finished. No files were modified.")
else
	terminal.info(string.format('Done! "%s" is ready.', trimmedName))
	terminal.hint({
		"Run 'lune run check' to confirm all 7 guardrail gates pass.",
		"Run 'rojo serve' and connect from Roblox Studio's Rojo plugin to start coding.",
	})
end

process.exit(0)
