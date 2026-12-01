-- Hops for bunny.yazi, opened with ' (see keymap.toml). Inside its menu,
-- <Enter> saves the current directory as a hop for the session and
-- <Backspace> goes back to the previous directory, and <Space> fuzzy
-- searches the hops with fzf.
require("bunny"):setup({
	hops = {
		{ key = "~", path = "~", desc = "Home" },
		{ key = ".", path = "~/.dotfiles", desc = "Dotfiles" },
		{ key = "c", path = "~/.config", desc = "Config files" },
		{ key = "p", path = "~/Projects", desc = "Projects" },
		{ key = "d", path = "~/Downloads", desc = "Downloads" },
		{ key = "D", path = "~/Documents", desc = "Documents" },
		{ key = "k", path = "~/Desktop", desc = "Desktop" },
		{ key = "b", path = "~/.local/bin", desc = "Local bin" },
		{ key = "t", path = "/tmp", desc = "Temp" },
	},
})
