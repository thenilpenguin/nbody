package main

import "core:mem"

main :: proc() {
	track := init_memory_tracker()
	defer free_memory_tracker(track)
	context.allocator = mem.tracking_allocator(track)

	g := game_init({w = WINDOW_WIDTH, h = WINDOW_HEIGHT})
	defer game_free(g)

	for g.status != .Exit {
		game_run(g)
	}
}
