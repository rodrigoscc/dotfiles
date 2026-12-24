-- Server side of ~/.local/bin/rex-s, run with `rex do`. Every `rex` process
-- costs ~30ms to start, so each step of the picker is one script run:
--
--   rex do ssh.lua mode=list
--     Prints fzf lines: host, kind, session, window, block (tab separated).
--     Open ssh panes in any session come first, then ~/.ssh/config hosts.
--
--   rex -C CLIENT do ssh.lua mode=open key=KEY sel=LINES origin_block=BLOCK
--     Opens what was picked. KEY is fzf's --expect key: enter opens a tab in
--     the "ssh" session, ctrl-v / ctrl-s split ORIGIN_BLOCK. An open pane is
--     focused whatever the key.

local SSH_SESSION_LABEL = "ssh"

local args = rex.args

-- Lists the sessions, and lets this script call methods on all of them.
local sessions = assert(rex.call("session.attach_all", { event_scope = "session" })).sessions

local function ssh_hosts()
	local hosts, seen = {}, {}
	for line in io.lines(os.getenv("HOME") .. "/.ssh/config") do
		local names = line:match("^%s*[Hh][Oo][Ss][Tt]%s+(.-)%s*$")
		if names then
			for name in names:gmatch("%S+") do
				if not name:find("[%*%?!]") and not seen[name] then
					seen[name] = true
					hosts[#hosts + 1] = name
				end
			end
		end
	end
	table.sort(hosts)
	return hosts, seen
end

local function list()
	local hosts, is_host = ssh_hosts()

	local out = {}
	for _, s in ipairs(sessions) do
		local res = assert(rex.session.list_blocks({ session_id = s.session_id }))
		for _, b in ipairs(res.blocks) do
			if b.window_id and is_host[b.label] then
				out[#out + 1] =
					table.concat({ b.label, "existing (" .. s.label .. ")", s.session_id, b.window_id, b.block_id }, "\t")
			end
		end
	end
	table.sort(out)

	for _, h in ipairs(hosts) do
		out[#out + 1] = h .. "\thost\t\t\t"
	end
	print(table.concat(out, "\n"))
end

local function open()
	local ssh_session
	for _, s in ipairs(sessions) do
		if s.label == SSH_SESSION_LABEL then
			ssh_session = s.session_id
		end
	end

	for line in args.sel:gmatch("[^\n]+") do
		local host, session_id, window_id, block_id = line:match("^(.-)\t.-\t(.-)\t(.-)\t(.*)$")
		local layout = rex.layout.block({
			flavor = "com.superlogical.terminal.shell",
			label = host,
			options = { command = { "ssh", host } },
		})

		if block_id ~= "" then
			assert(rex.session.focus_block({ session_id = session_id, block_id = block_id }))
		elseif args.key == "ctrl-v" or args.key == "ctrl-s" then
			-- The picker floats in the origin's session, so that's the default one.
			assert(rex.session.new_split({
				anchor_id = args.origin_block,
				direction = args.key == "ctrl-v" and "horizontal" or "vertical",
				side = "after",
				focus = true,
				layout = layout,
			}))
		elseif ssh_session then
			session_id = ssh_session
			window_id = assert(rex.session.new_window({
				session_id = ssh_session,
				window_label = host,
				layout = layout,
			})).window_id
		else
			local res = assert(rex.call("session.create", {
				label = SSH_SESSION_LABEL,
				initial_windows = { { window_label = host, layout = layout } },
			}))
			ssh_session = res.session_id
			session_id, window_id = ssh_session, res.initial_windows[1].window_id
		end

		if window_id ~= "" then
			rex.client.queue("session.select", { session_id = session_id, window_id = window_id })
		end
	end
end

if args.mode == "list" then
	list()
else
	open()
end
