rex.action({
	name = "navigate",
	title = "Focus Pane (Vim-Aware)",
	category = "Pane",
	args = { direction = "string", key = "string" },
	run = function(ctx, args)
		local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
		local name = p and p.foreground and p.foreground.name
		if name == "vim" or name == "nvim" or name == "fzf" then
			rex.client.queue("pane.send_key", { key = args.key })
		else
			rex.client.queue("pane.focus", { direction = args.direction, wrap = false })
		end
	end,
})

rex.bind("alt+q", "session.close")
rex.bind("alt+s", "session.switch")

rex.bind("cmd+w", "client.tab.close")
rex.bind("cmd+r", "client.tab.rename")

-- client.tab.goto counts tabs across sessions; this stays in the current one
rex.action({
	name = "tab_goto",
	title = "Go to Tab in Session",
	category = "Tab",
	args = { index = "integer" },
	run = function(ctx, args)
		local tab = assert(rex.session.view({})).windows[args.index]
		if tab then
			rex.client.queue("session.select", { session_id = ctx.session_id, window_id = tab.window_id })
		end
	end,
})
for i = 1, 9 do
	rex.bind("cmd+" .. i, "tab_goto", { index = i })
end

rex.bind("cmd+shift+v", "pane.split.right")
rex.bind("cmd+shift+x", "pane.balance")

rex.bind("cmd+m", "pane.zoom")

rex.bind("cmd+h", "navigate", { direction = "left", key = "alt+h" })
rex.bind("cmd+j", "navigate", { direction = "down", key = "alt+j" })
rex.bind("cmd+k", "navigate", { direction = "up", key = "alt+k" })
rex.bind("cmd+l", "navigate", { direction = "right", key = "alt+l" })

rex.bind("cmd+shift+h", "pane.resize", { direction = "left" }) -- narrower
rex.bind("cmd+shift+l", "pane.resize", { direction = "right" }) -- wider
rex.bind("cmd+shift+k", "pane.resize", { direction = "up" }) -- taller
rex.bind("cmd+shift+j", "pane.resize", { direction = "down" }) -- shorter

rex.bind("cmd+u", "client.scroll.page_up") -- scroll_page_up
rex.bind("cmd+d", "client.scroll.page_down") -- scroll_page_down

rex.bind("cmd+shift+p", "client.palette.toggle") -- command_palette
rex.bind("cmd+p", "pane.go_to")

-- Plugins

-- Toggle between the current and the last visited session
require("plugins.last-session")
rex.bind("alt+ctrl+s", "session_last")

-- SSH picker (port of ~/.local/bin/kitty-s)
require("plugins.ssh")
rex.bind("alt+g", "ssh_pick")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: 186bd27442d8f17d
dofile("/Users/rsantacruz/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/Users/rsantacruz/.local/bin/leaf" } })
-- open: idle classic extensions:66dde6f4b4d039ad
-- <<< leaf <<<
