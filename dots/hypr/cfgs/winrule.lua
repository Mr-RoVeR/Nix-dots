hl.window_rule({
	match = { class = ".*" },
	suppress_event = "maximize",
})
hl.window_rule({
	match = { class = "^(kitty)$" },
	tile = true,
})
hl.window_rule({
	match = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$" },
	float = true,
	center = true,
})
hl.window_rule({
	match = { class = "^(nm-connection-editor)$" },
	float = true,
	center = true,
})
hl.window_rule({
	match = { class = "^(kitty-btop)$" },
	float = true,
	size = { 1400, 800 },
	center = true,
})
hl.window_rule({
	match = { class = "^([Bb]lueman-manager)$" },
	float = true,
	center = true,
})
hl.window_rule({
	match = { class = "^(nwg-displays|nwg-look)$" },
	float = true,
	center = true,
})
hl.window_rule({
	match = { class = "^(xdg-desktop-portal-gtk)$" },
	float = true,
	center = true,
})
