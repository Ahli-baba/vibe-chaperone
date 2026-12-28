--!strict

-- Compiles canonical rules and SDLC skills from .ai/ into tool-specific instruction files:
--   - AGENTS.md
--   - CLAUDE.md
--   - .cursor/rules/roblox-guardrails.mdc
--   - .github/copilot-instructions.md
--
-- Also validates that every .ai/skills/*.md file contains the required SDLC metadata:
--   # Title, 1-line summary, ## Metadata (Phase, Triggers, Exit Gate), and ## Steps.
--
-- Usage:
--   lune run sync-ai          (validate skills and regenerate all adapter files)
--   lune run sync-ai --check  (validate skills and fail if any adapter file is out of date)

local fs = require("@lune/fs")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

type SkillInfo = {
	title: string,
	fileName: string,
	summary: string,
	phase: string,
	triggers: string,
	exitGate: string,
}

type SkillParseResult = {
	skill: SkillInfo?,
	errors: { string },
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

local function escapeTableCell(text: string): string
	local escaped = string.gsub(text, "|", "\\|")
	return terminal.trim(escaped)
end

local function parseSkill(fileName: string, rawContent: string): SkillParseResult
	local content = normalizeLf(rawContent)
	local title: string? = nil
	local summary: string? = nil
	local phase: string? = nil
	local triggers: string? = nil
	local exitGate: string? = nil
	local hasSteps = false

	local inMetadata = false
	for line in string.gmatch(content, "([^\n]*)\n") do
		local trimmed = terminal.trim(line)

		if title == nil then
			local heading = string.match(trimmed, "^#%s+(.+)$")
			if heading then
				title = terminal.trim(heading)
			end
			continue
		end

		if summary == nil and trimmed ~= "" then
			if string.sub(trimmed, 1, 1) ~= "#" then
				summary = trimmed
				continue
			end
		end

		if string.match(trimmed, "^##%s+Metadata$") then
			inMetadata = true
			continue
		end

		if string.match(trimmed, "^##%s+Steps$") then
			hasSteps = true
			inMetadata = false
			continue
		end

		if string.match(trimmed, "^##%s+") then
			inMetadata = false
			continue
		end

		if inMetadata then
			local phaseMatch = string.match(trimmed, "^%-%s*%*%*Phase:%*%*%s*(.+)$")
			if phaseMatch then
				phase = terminal.trim(phaseMatch)
				continue
			end
			local triggersMatch = string.match(trimmed, "^%-%s*%*%*Triggers:%*%*%s*(.+)$")
			if triggersMatch then
				triggers = terminal.trim(triggersMatch)
				continue
			end
			local exitGateMatch = string.match(trimmed, "^%-%s*%*%*Exit Gate:%*%*%s*(.+)$")
			if exitGateMatch then
				exitGate = terminal.trim(exitGateMatch)
				continue
			end
		end
	end

	local errors: { string } = {}
	if not title or title == "" then
		table.insert(errors, "Missing '# Title' heading on line 1.")
	end
	if not summary or summary == "" then
		table.insert(errors, "Missing 1-line summary directly under the title.")
	end
	if not phase or phase == "" then
		table.insert(errors, "Missing '- **Phase:** ...' under '## Metadata'.")
	end
	if not triggers or triggers == "" then
		table.insert(errors, "Missing '- **Triggers:** ...' under '## Metadata'.")
	end
	if not exitGate or exitGate == "" then
		table.insert(errors, "Missing '- **Exit Gate:** ...' under '## Metadata'.")
	end
	if not hasSteps then
		table.insert(errors, "Missing '## Steps' section.")
	end

	if #errors > 0 then
		return {
			skill = nil,
			errors = errors,
		}
	end

	return {
		skill = {
			title = title :: string,
			fileName = fileName,
			summary = summary :: string,
			phase = phase :: string,
			triggers = triggers :: string,
			exitGate = exitGate :: string,
		},
		errors = {},
	}
end

local function buildRoutingSection(skills: { SkillInfo }): string
	if #skills == 0 then
		return "## SDLC Skill Routing\n\nNo skills found in `.ai/skills/`.\n"
	end

	local lines: { string } = {
		"## SDLC Skill Routing",
		"",
		"Follow the Software Development Life Cycle (SDLC) in order. Read the matching skill file before starting a phase:",
		"",
		"| Phase | Skill | File | When to use (Triggers) | Exit Gate |",
		"| --- | --- | --- | --- | --- |",
	}

	for _, skill in skills do
		local relativePath = SKILLS_DIR .. "/" .. skill.fileName
		table.insert(
			lines,
			string.format(
				"| %s | %s | `%s` | %s | %s |",
				escapeTableCell(skill.phase),
				escapeTableCell(skill.title),
				relativePath,
				escapeTableCell(skill.triggers),
				escapeTableCell(skill.exitGate)
			)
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
local schemaFailures = 0

if fs.isDir(SKILLS_DIR) then
	local entries = fs.readDir(SKILLS_DIR)
	table.sort(entries)
	for _, entry in entries do
		local skillPath = SKILLS_DIR .. "/" .. entry
		if fs.isFile(skillPath) and endsWith(entry, ".md") then
			local parsed = parseSkill(entry, fs.readFile(skillPath))
			if #parsed.errors > 0 then
				terminal.fail("Invalid skill schema: " .. skillPath)
				terminal.hint(parsed.errors)
				schemaFailures += 1
			elseif parsed.skill ~= nil then
				table.insert(skills, parsed.skill)
			end
		end
	end
end

if schemaFailures > 0 then
	print("")
	terminal.fail(
		"Skill metadata validation failed",
		string.format("%d invalid skill file(s)", schemaFailures)
	)
	terminal.hint({
		"Every .ai/skills/*.md file needs: '# Title', 1-line summary, '## Metadata' (Phase, Triggers, Exit Gate), and '## Steps'.",
	})
	process.exit(1)
end

local routingSection = buildRoutingSection(skills)
local canonicalBody = rulesBody .. "\n" .. routingSection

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
				.. "description: vibe-chaperone Roblox development guardrails, SDLC workflow, server authority, and pure-logic verification.\n"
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
	terminal.info("Checking AI instruction files and SDLC skill schemas against .ai/...")
	terminal.header("AI Rule Sync Check")

	terminal.pass("SDLC skill schemas", string.format("%d valid skill file(s)", #skills))

	local passed = 1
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

	terminal.pass("Validated SDLC skill schemas", string.format("%d valid skill file(s)", #skills))

	for _, target in targets do
		ensureParentDir(target.path)
		fs.writeFile(target.path, target.content)
		terminal.pass("Synced " .. target.path)
	end

	terminal.summary(#targets + 1, 0, 0)
	process.exit(0)
end
