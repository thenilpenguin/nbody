package main

input_toggle_pause :: proc(g: ^Game) {
	if g.status == .Playing {
		g.status = .Paused
	} else if g.status == .Paused {
		g.status = .Playing
	}
}
