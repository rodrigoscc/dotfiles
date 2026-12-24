-- Seamless navigation between nvim windows and Rex panes.
-- Rex's `navigate` action sends alt+hjkl to nvim; when nvim is already at
-- the edge in that direction, hand focus back to Rex.

if not vim.env.REX_BLOCK then
	return
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	vim.keymap.set({ "n", "t" }, "<M-" .. key .. ">", function()
		local win = vim.api.nvim_get_current_win()
		vim.cmd.wincmd(key)
		if vim.api.nvim_get_current_win() == win then
			vim.system({ "rex", "focus", dir })
		end
	end, {
		silent = true,
		desc = "Navigate " .. dir .. " (nvim window or Rex pane)",
	})
end
