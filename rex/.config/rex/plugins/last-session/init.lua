-- Go to the session visited before the current one.
--
-- focus_history.reverse with not_session_id returns the most recent pane
-- outside the current session. Switching sessions in the app records a new
-- focus entry, so pressing again from there leads back: repeated presses
-- toggle between the same two sessions, and any other way of moving between
-- sessions (sidebar, pickers) is accounted for.
--
-- The history belongs to the user account, not the app, so panes focused by
-- rex commands (e.g. an agent's `rex split`) count as visits too.

rex.action({
	name = "session_last",
	title = "Go to Last Session",
	category = "Session",
	keywords = "session last previous recent toggle alternate back",
	run = function(ctx)
		-- The lookup starts from the latest focus change, which isn't always
		-- the pane you're looking at: closing a floating pane (the ssh picker)
		-- refocuses a pane in the session you just left. Focusing the current
		-- pane first makes it the starting point.
		rex.session.focus_block({ block_id = ctx.block_id })

		local res = assert(rex.call("focus_history.reverse", { not_session_id = ctx.session_id }))
		if res.reversed then
			rex.client.queue("session.select", { session_id = res.session_id, window_id = res.window_id })
		end
	end,
})
