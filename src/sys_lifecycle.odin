package main

sys_lifecycle :: proc(g: ^Game) {
	if g.world.lifecycle_events_count == 0 {
		return
	}

	for i in 0 ..< g.world.lifecycle_events_count {
		switch ev in g.world.lifecycle_events[i] {
		case Event_CreateEntity:
			entity_create(g, ev.entity)
		case Event_DestroyEntity:
			entity_free(g, ev.handle)
		}
	}

	g.world.lifecycle_events_count = 0
}
