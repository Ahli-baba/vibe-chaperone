--!strict

-- Compiles canonical rules and skills from .ai/ into tool-specific instruction files:
--   - AGENTS.md
--   - CLAUDE.md
--   - .cursor/rules/roblox-guardrails.mdc
--   - .github/copilot-instructions.md
--
-- Usage:
--   lune run sync-ai          (regenerate all adapter files)
--   lune run sync-ai --check  (fail if any adapter file is missing or out of date)

local fs = require("@lune/fs")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

type SkillInfo = {
	title: string,
	fileName: string,
	summary: string,
}

type OutputTarget = {
	path: string,
	content: string,
}

local RULES_PATH = ".ai/rules.md"
local SKILLS_DIR = ".ai/skills"
local GENERATED_NOTICE =
	"<!-- GENERATED FILE — DO NOT EDIT DIRECTLY. Edit .ai/rules.md or .ai/skills/*.md and run 'lune run sync-ai'. -->"

local function normalizeLf(text: string): string
	local normalized = string.gsub(text, "\r\n", "\n")
	normalized = string.gsub(normalized, "\r", "\n")
	normalized = string.gsub(normalized, "\n+$", "")
	return normalized .. "\n"
end

local function endsWith(text: string, suffix: string): boolean
	if #suffix > #text then
		return false
	end
	return string.sub(text, -#suffix) == suffix
end

local function extractSkillInfo(fileName: string, rawContent: string): SkillInfo
	local content = normalizeLf(rawContent)
	local title: string? = nil
	local summary: string? = nil

	for line in string.gmatch(content, "([^\n]*)\n") do
		local trimmed = terminal.trim(line)
		if title == nil then
			local heading = string.match(trimmed, "^#%s+(.+)$")
			if heading then
				title = terminal.trim(heading)
			end
		elseif summary == nil and trimmed ~= "" then
			if string.sub(trimmed, 1, 1) ~= "#" then
				summary = trimmed
				break
			end
		end
	end

	local fallbackTitle = string.sub(fileName, 1, -4) -- strip ".md"
	return {
		title = title or fallbackTitle,
		fileName = fileName,
		summary = summary or "See skill file for details.",
	}
end

local function buildSkillsSection(skills: { SkillInfo }): string
	if #skills == 0 then
		return "## Modular Skills\n\nNo skills found in `.ai/skills/`.\n"
	end

	local lines: { string } = {
		"## Modular Skills",
		"",
		"Read the matching skill file before starting one of these workflows:",
		"",
		"| Skill | File | When to use |",
		"| --- | --- | --- |",
	}

	for _, skill in skills do
		local relativePath = SKILLS_DIR .. "/" .. skill.fileName
		table.insert(
			lines,
			string.format("| %s | `%s` | %s |", skill.title, relativePath, skill.summary)
		)
	end

	return table.concat(lines, "\n") .. "\n"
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

local checkOnly = false
for _, arg in process.args do
	if arg == "--check" then
		checkOnly = true
	end
end

if not fs.isFile(RULES_PATH) then
	terminal.fail("Missing canonical rules file", RULES_PATH)
	terminal.hint({
		"Create " .. RULES_PATH .. " before running 'lune run sync-ai'.",
	})
	process.exit(1)
end

local rulesBody = normalizeLf(fs.readFile(RULES_PATH))

local skills: { SkillInfo } = {}
if fs.isDir(SKILLS_DIR) then
	local entries = fs.readDir(SKILLS_DIR)
	table.sort(entries)
	for _, entry in entries do
		local skillPath = SKILLS_DIR .. "/" .. entry
		if fs.isFile(skillPath) and endsWith(entry, ".md") then
			table.insert(skills, extractSkillInfo(entry, fs.readFile(skillPath)))
		end
	end
end

local skillsSection = buildSkillsSection(skills)
local canonicalBody = rulesBody .. "\n" .. skillsSection

local targets: { OutputTarget } = {
	{
		path = "AGENTS.md",
		content = normalizeLf(
			GENERATED_NOTICE
				.. "\n\n"
				.. "<!-- Adapter for Codex, Antigravity, OpenCode, and other AGENTS.md-aware assistants. -->\n\n"
				.. canonicalBody
		),
	},
	{
		path = "CLAUDE.md",
		content = normalizeLf(
			GENERATED_NOTICE
				.. "\n\n"
				.. "<!-- Adapter for Claude Code. Read relevant .ai/skills/*.md files before specialized tasks and run 'lune run check' before committing. -->\n\n"
				.. canonicalBody
		),
	},
	{
		path = ".cursor/rules/roblox-guardrails.mdc",
		content = normalizeLf(
			"---\n"
				.. "description: vibe-chaperone Roblox development guardrails, server authority, pure-logic boundary, and verification workflow.\n"
				.. "alwaysApply: true\n"
				.. "---\n\n"
				.. GENERATED_NOTICE
				.. "\n\n"
				.. canonicalBody
		),
	},
	{
		path = ".github/copilot-instructions.md",
		content = normalizeLf(
			GENERATED_NOTICE
				.. "\n\n"
				.. "<!-- Adapter for GitHub Copilot. -->\n\n"
				.. canonicalBody
		),
	},
}

if checkOnly then
	terminal.info("Checking AI instruction files against .ai/...")
	terminal.header("AI Rule Sync Check")

	local passed = 0
	local failed = 0

	for _, target in targets do
		if not fs.isFile(target.path) then
			terminal.fail(target.path, "missing")
			failed += 1
		elseif fs.readFile(target.path) ~= target.content then
			terminal.fail(target.path, "out of sync with .ai/")
			failed += 1
		else
			terminal.pass(target.path, "up to date")
			passed += 1
		end
	end

	if failed > 0 then
		terminal.hint({
			"Run 'lune run sync-ai' to regenerate AI instruction files from .ai/.",
		})
		terminal.summary(passed, 0, failed)
		process.exit(1)
	end

	terminal.summary(passed, 0, 0)
	process.exit(0)
else
	terminal.info("Syncing AI instruction files from .ai/...")
	terminal.header("AI Rule Sync")

	for _, target in targets do
		ensureParentDir(target.path)
		fs.writeFile(target.path, target.content)
		terminal.pass("Synced " .. target.path)
	end

	terminal.summary(#targets, 0, 0)
	process.exit(0)
end
