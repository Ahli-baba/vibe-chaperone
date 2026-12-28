--!strict

-- Pure-Lune unit test runner for tests/*.spec.luau files.
-- Run with: lune run test

local fs = require("@lune/fs")
local process = require("@lune/process")
local terminal = require("./lib/terminal")

type TestCase = {
	name: string,
	fn: () -> (),
}

local TESTS_DIR = "tests"

if not fs.isDir(TESTS_DIR) then
	terminal.fail("Tests folder missing", TESTS_DIR)
	terminal.hint({
		"Create a 'tests/' folder with at least one '*.spec.luau' file.",
	})
	process.exit(1)
end

local entries = fs.readDir(TESTS_DIR)
local specFiles: { string } = {}
for _, entry in entries do
	if string.sub(entry, -10) == ".spec.luau" then
		table.insert(specFiles, entry)
	end
end
table.sort(specFiles)

if #specFiles == 0 then
	terminal.fail("No test files found", TESTS_DIR .. "/*.spec.luau")
	terminal.hint({
		"Add a test file ending in '.spec.luau' inside the 'tests/' folder.",
	})
	process.exit(1)
end

local passed = 0
local failed = 0

terminal.info("Running pure-Lune unit tests...")

for _, fileName in specFiles do
	local moduleName = string.sub(fileName, 1, -6) -- strip ".luau"
	local requirePath = "../" .. TESTS_DIR .. "/" .. moduleName
	terminal.header(fileName)

	local loadOk, loaded = pcall(function()
		return require(requirePath) :: any
	end)

	if not loadOk then
		terminal.fail("Could not load test file", fileName)
		terminal.hint({ tostring(loaded) })
		failed += 1
		continue
	end

	if type(loaded) ~= "table" then
		terminal.fail("Invalid test file", fileName)
		terminal.hint({
			"Spec files must return an array of { name = ..., fn = function() ... end }.",
		})
		failed += 1
		continue
	end

	local cases = loaded :: { TestCase }
	for _, testCase in cases do
		local ok, err = pcall(testCase.fn)
		if ok then
			terminal.pass(testCase.name)
			passed += 1
		else
			terminal.fail(testCase.name)
			terminal.hint({ tostring(err) })
			failed += 1
		end
	end
end

terminal.summary(passed, 0, failed)

if failed == 0 then
	process.exit(0)
else
	process.exit(1)
end
