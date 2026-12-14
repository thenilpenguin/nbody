package main

import "core:mem"

main :: proc() {
	track := init_memory_tracker()
	defer free_memory_tracker(track)
	context.allocator = mem.tracking_allocator(track)

	g := game_init({w = 1440, h = 960})
	defer game_free(g)

	for g.status != .Exit {
		game_run(g)
	}
}
