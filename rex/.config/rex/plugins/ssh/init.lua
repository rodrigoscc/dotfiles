-- SSH picker for Rex, the Rex take on ~/.local/bin/kitty-s.
--
-- Opens ~/.local/bin/rex-s (fzf) in a floating pane over the current window.
-- rex.ui.pick can't tell which key confirmed a choice, so the picker is fzf:
-- Enter opens a tab in the "ssh" session, ctrl-v / ctrl-s split the pane that
-- was focused, and an already open ssh pane is focused instead.

rex.action({
	name = "ssh_pick",
	title = "SSH: Open Host…",
	category = "SSH",
	keywords = "ssh host remote",
	run = function(ctx)
		assert(rex.session.new_layer({
			focus = true,
			bounds = { 0.15, 0.15, 0.7, 0.7 },
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				label = "ssh picker",
				options = {
					command = { os.getenv("HOME") .. "/.local/bin/rex-s", ctx.block_id, ctx.client_id },
				},
			}),
		}))
	end,
})
