local lazy = require("lazy")
local helpers = require("nurl.helpers")

vim.keymap.set("n", "<leader>L", lazy.show, { desc = "show lazy" })
vim.keymap.set("n", "<leader>M", "<cmd>Mason<cr>", { desc = "show mason" })

vim.keymap.set("x", "J", ":move '>+1<CR>gv=gv", { silent = true })
vim.keymap.set("x", "K", ":move '<-2<CR>gv=gv", { silent = true })
vim.keymap.set("x", "H", "<gv")
vim.keymap.set("x", "L", ">gv")

vim.keymap.set("x", "<", "<gv")
vim.keymap.set("x", ">", ">gv")

vim.keymap.set("n", "J", "mzJ`z")

vim.keymap.set("n", "<C-g>", "<cmd>tab Git<cr>", { desc = "Git" })

vim.keymap.set("n", "<localleader>y", [[mzgg"+yG`z]], { desc = "copy buffer" })
vim.keymap.set("n", "<localleader>c", [[ggVGc]], { desc = "change buffer" })

local function copy_json_as_lua(lines)
	local text = vim.fn.join(lines, "\n")
	local lua_table = vim.json.decode(text)
	local lua_table_raw = vim.inspect(lua_table)
	vim.fn.setreg("+", lua_table_raw)
	vim.print("Lua table copied to clipboard")
end

vim.keymap.set("n", "<localleader>l", function()
	copy_json_as_lua(vim.api.nvim_buf_get_lines(0, 0, -1, false))
end, { desc = "copy JSON as lua table" })

vim.keymap.set("x", "<localleader>l", function()
	local lines = vim.fn.getregion(vim.fn.getpos("'<"), vim.fn.getpos("'>"), {
		type = vim.fn.visualmode(),
	})
	copy_json_as_lua(lines)
end, { desc = "copy selected JSON as lua table" })

local function send_buffer_to_tmux(pane)
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local text = vim.fn.join(lines, "\n")
	vim.system({ "tmux", "send-keys", "-t", pane, "-l", text .. "\n" })
end

vim.keymap.set("n", "<localleader>r", function()
	send_buffer_to_tmux(":.+")
end, { desc = "send buffer to tmux" })

vim.keymap.set("n", "<C-s>", "<cmd>silent write<cr>")

-- Default <C-w>t is useless to me, <C-w>T is more useful
vim.keymap.set("n", "<C-w>t", "<C-w>T")

vim.keymap.set("n", "<leader>tw", function()
	vim.wo.wrap = not vim.wo.wrap
	vim.cmd.redrawstatus()
end, { desc = "toggle wrap" })

vim.keymap.set("n", "<leader>tn", function()
	vim.wo.relativenumber = not vim.wo.relativenumber
end, { desc = "toggle relative numbers" })

-- Paste preserving previous copy
vim.keymap.set({ "n", "v" }, "<leader>sp", [["_dP]], { desc = "special paste" })
-- Delete preserving previous copy
vim.keymap.set({ "n", "v" }, "<leader>sd", [["_d]], { desc = "special delete" })

vim.keymap.set(
	{ "n", "v" },
	"<leader>y",
	[["+y]],
	{ desc = "yank to system clipboard" }
)
vim.keymap.set("n", "<leader>Y", [["+Y]], { desc = "yank to system clipboard" })

-- This is going to get me cancelled
vim.keymap.set("i", "<C-c>", "<Esc>")

-- Super Esc key.
vim.keymap.set("n", "<Esc>", function()
	vim.schedule(function()
		vim.cmd([[nohlsearch]])
		vim.cmd([[echon '']]) -- Clear command line
		vim.cmd.NoiceDismiss()
		vim.cmd([[pclose]])
		vim.cmd([[redrawstatus]])

		-- Clear multicursors
		local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
		vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
	end)
	return "<Esc>"
end, { expr = true })

vim.keymap.set("n", "<C-k>", "<cmd>execute 'cprev | normal zz'<cr>")
vim.keymap.set("n", "<C-j>", "<cmd>execute 'cnext | normal zz'<cr>")
vim.keymap.set("n", "<C-l>", "<cmd>execute 'cnfile | normal zz'<cr>")
vim.keymap.set("n", "<C-h>", "<cmd>execute 'cpfile | normal zz'<cr>")
vim.keymap.set("n", "<leader>k", "<cmd>execute 'lprev | normal zz'<cr>")
vim.keymap.set("n", "<leader>j", "<cmd>exeucte 'lnext | normal zz'<cr>")

-- Yup, these are actually useful
vim.keymap.set("n", "j", "gj")
vim.keymap.set("n", "k", "gk")

vim.keymap.set(
	"n",
	"<leader>w",
	[[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]]
)
vim.keymap.set(
	"n",
	"<leader>W",
	[[:s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]]
)
vim.keymap.set("v", "<leader>w", [[y:%s/<C-r>"/<C-r>"/gI<Left><Left><Left>]])
vim.keymap.set("v", "<leader>W", [[y:s/<C-r>"/<C-r>"/gI<Left><Left><Left>]])

vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

vim.keymap.set("n", "<leader>sf", function()
	vim.cmd("so")

	local current_buffer = vim.fn.expand("%")
	local sourced_packer = string.find(current_buffer, "packer.lua")
	if sourced_packer then
		vim.cmd.PackerClean()
		vim.cmd.PackerInstall()
		vim.cmd.PackerCompile()
	end
end, { desc = "source file" })

-- vim.keymap.set("t", "<esc>", "<c-\\><c-n>")

vim.keymap.set("n", "<leader>ts", "<cmd>TSJToggle<cr>")

vim.keymap.set("n", "md", "<cmd>diffthis<cr>")
vim.keymap.set("n", "mD", "<cmd>diffoff!<cr>")

vim.keymap.set(
	"n",
	"<leader>m",
	"<cmd>tab split<cr>",
	{ desc = "maximize window to tab" }
)

vim.keymap.set("n", "<bs>", "<C-^>", { desc = "switch to last buffer" })

vim.keymap.set("n", "<leader>tC", function()
	vim.o.list = not vim.o.list
end, { desc = "toggle list chars" })

local go_tests_query = vim.treesitter.query.parse(
	"go",
	[[
[
 (function_declaration
   name: (identifier) @function_name
   (#lua-match? @function_name "^Test.*"))
 (
  (method_declaration
    receiver: (parameter_list (parameter_declaration type: (pointer_type (type_identifier) @suite_name)))
    name: (field_identifier) @method_name
    (#lua-match? @method_name "^Test.*"))
  (function_declaration name: (identifier) @suite_function body: (block (statement_list (expression_statement (call_expression function: (selector_expression) @suite_run (#eq? @suite_run "suite.Run") arguments: (argument_list (call_expression function: (identifier) @call (#eq? @call "new") arguments: (argument_list (type_identifier) @suite_name_2 (#eq? @suite_name @suite_name_2)))))))))
  )
]
]]
)

local go_package_query = vim.treesitter.query.parse(
	"go",
	[[
	(package_clause (package_identifier) @package_name)
	]]
)

local function debug_testify(test, suite, package)
	if package == "main" then
		package = ""
	end

	require("dap").run({
		type = "go",
		name = "test",
		request = "launch",
		mode = "test",
		program = "./" .. package,
		args = {
			"-test.run",
			suite .. "/" .. test,
		},
	})
end

local function debug(test, package)
	require("dap").run({
		type = "go",
		name = "test",
		request = "launch",
		mode = "test",
		program = "./" .. package,
		args = {
			"-test.run",
			test,
		},
	})
end

function DebugGoTest()
	local parser = vim.treesitter.get_parser(0, "go")
	local tree = parser:parse()[1]

	local _, package_node, _ = go_package_query:iter_captures(tree:root(), 0)()
	local package = vim.treesitter.get_node_text(package_node, 0)

	local all_tests = {}

	for _, match in go_tests_query:iter_matches(tree:root(), 0) do
		local test = {}

		for id, node in pairs(match) do
			local capture_name = go_tests_query.captures[id]
			local capture_value = vim.treesitter.get_node_text(node, 0)

			if capture_name == "function_name" then
				test["name"] = capture_value
				test["type"] = "default"
			elseif capture_name == "method_name" then
				test["name"] = capture_value
				test["type"] = "testify"
			else
				test[capture_name] = capture_value
			end
		end

		table.insert(all_tests, test)
	end

	vim.ui.select(all_tests, {
		prompt = "Debug a test",
		format_item = function(test)
			if test.type == "testify" then
				return test.name .. " (" .. test.suite_function .. ")"
			end
			return test.name
		end,
	}, function(test)
		if test == nil then
			return
		end

		if test.type == "default" then
			debug(test.name, package)
		else
			debug_testify(test.name, test.suite_function, package)
		end
	end)
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "go",
	callback = function()
		vim.keymap.set(
			"n",
			"<localleader>d",
			DebugGoTest,
			{ buffer = true, desc = "go: debug" }
		)
	end,
})

local function init_prettier()
	local prettier_config = {
		semi = true,
		tabWidth = 4,
		singleQuote = false,
		trailingComma = "all",
	}

	local prettier_config_str = vim.fn.json_encode(prettier_config)

	vim.fn.writefile({ prettier_config_str }, ".prettierrc.json")
end

vim.api.nvim_create_user_command("InitPrettier", init_prettier, {})

vim.keymap.set(
	"x",
	"<leader>fj",
	":!jq --indent 4<cr>",
	{ desc = "format json" }
)
vim.keymap.set(
	"n",
	"<leader>fj",
	":'{+1,'}-1!jq --indent 4<cr>",
	{ desc = "format json" }
)

vim.keymap.set(
	"n",
	"<C-w>]",
	"<cmd>normal! <C-w>v<C-]>zt<cr>",
	{ desc = "go to tag in vertical split" }
)

vim.keymap.set("n", "]b", function()
	vim.g.set_jump(function()
		vim.cmd.bnext()
	end, function()
		vim.cmd.bprevious()
	end)

	vim.cmd.bnext()
end)
vim.keymap.set("n", "[b", function()
	vim.g.set_jump(function()
		vim.cmd.bnext()
	end, function()
		vim.cmd.bprevious()
	end)

	vim.cmd.bprevious()
end)

local function put_indent_after_linewise(register, count)
	register = register or vim.v.register
	count = count or vim.v.count1

	local body = vim.fn.getreg(register)
	local regtype = vim.fn.getregtype(register)
	vim.fn.setreg(register, body, "l")
	vim.cmd(string.format('normal! %d"%s]p', count, register))
	vim.fn.setreg(register, body, regtype)
end

local function put_indent_before_linewise(register, count)
	register = register or vim.v.register
	count = count or vim.v.count1

	local body = vim.fn.getreg(register)
	local regtype = vim.fn.getregtype(register)
	vim.fn.setreg(register, body, "l")
	vim.cmd(string.format('normal! %d"%s[p', count, register))
	vim.fn.setreg(register, body, regtype)
end

vim.keymap.set(
	"n",
	"[p",
	put_indent_before_linewise,
	{ desc = "Paste Above Line" }
)
vim.keymap.set(
	"n",
	"]p",
	put_indent_after_linewise,
	{ desc = "Paste Below Line" }
)

---@param next_url string
---@param orig_url string
local function complete_url(next_url, orig_url)
	local base_url = orig_url:match("(%w+://[^/]+)")
	local is_complete = next_url:match("%w+://")
	if not is_complete then
		next_url = next_url:gsub("^/", "", 1)
		return base_url .. "/" .. next_url
	end

	return next_url
end

local function super_gx()
	local cursor_url = vim.fn.expand("<cfile>")

	local request = Nurl.get_request()
	if not request then
		-- Default gx implementation if cursor isn't in a Nurl response buffer.
		vim.ui.open(cursor_url)
		return
	end

	-- Will send the same headers, since they may include authentication.
	local orig_headers = request.headers
	local orig_url = helpers.url(request.url)

	cursor_url = complete_url(cursor_url, orig_url)

	if vim.v.count == 0 then
		-- Display response in the current window
		Nurl.send(
			{ cursor_url, headers = orig_headers },
			{ display = { win = vim.api.nvim_get_current_win() } }
		)
	else
		-- Create new window if a count is given before pressing `gx`.
		Nurl.send({ cursor_url, headers = orig_headers }, { display = true })
	end
end

vim.keymap.set("n", "gx", super_gx, { desc = "Super gx" })

vim.keymap.set("n", "<leader>z", "1z=", { desc = "Quick spell fix" })

vim.cmd.packadd("nvim.undotree")
vim.keymap.set(
	"n",
	"<leader>tu",
	"<cmd>Undotree<cr>",
	{ desc = "toggle undo tree" }
)

-- From: https://neovim.io/doc/user/repeat/#edit-repeat
local last ---@type vim.event.cmdatom.data?
vim.api.nvim_create_autocmd("CmdAtom", {
	callback = function(ev)
		local is_redo_or_undo = ev.data.changed
			and (ev.data.undoseq or 0) <= (vim.b[ev.buf].maxseq or 0)
		vim.b[ev.buf].maxseq =
			math.max(vim.b[ev.buf].maxseq or 0, ev.data.undoseq or 0)
		if ev.data.changed and not is_redo_or_undo and ev.data.lhs ~= "." then
			last = ev.data
		end
	end,
})

vim.keymap.set("n", ".", function()
	-- Multicursors: degrade to builtin "." (cascades).
	local mc = vim.api.nvim_create_namespace("nvim.multicursor")
	if #vim.api.nvim_buf_get_extmarks(0, mc, 0, -1, { limit = 1 }) > 0 then
		vim.api.nvim_feedkeys(".", "n", false)
		return
	end
	-- CmdAtom is deferred; schedule the replay, in case "." follows an edit.
	vim.schedule(function()
		if last then
			vim.api.nvim_feedkeys(
				last.keys or last.lhs,
				last.keys and "n" or "m",
				false
			)
		end
	end)
end)
