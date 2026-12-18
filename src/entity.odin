package main

Entity_Handle :: struct {
	idx: u32,
	gen: u32,
}

Event_DestroyEntity :: struct {
	handle: Entity_Handle,
}

Event_Lifecycle :: union {
	Event_DestroyEntity,
}

entity_create :: proc(g: ^Game) -> Entity_Handle {
	idx: u32

	if g.free_entities_count > 0 {
		g.free_entities_count -= 1
		idx = g.free_entities[g.free_entities_count]
	} else {
		assert(g.entities_count < MAX_ENTITIES, "entity pool exhausted")
		idx = g.entities_count
		g.entities_count += 1
	}

	gen := g.entities[idx].gen
	if gen == 0 {
		gen = 1
	}

	g.entities[idx] = Entity {
		alive = true,
		gen   = gen,
	}

	return Entity_Handle{idx = idx, gen = gen}
}

entity_add_physics :: proc(g: ^Game, h: Entity_Handle, c: Physics_Component) {
	assert(entity_is_alive(g, h), "entity must be alive")
	assert(.Physics not_in g.entities[h.idx].sig, "entity already has physics component")
	g.entities[h.idx].physics = c
	g.entities[h.idx].sig += {.Physics}
}

entity_add_star :: proc(g: ^Game, h: Entity_Handle, c: Star_Component) {
	assert(entity_is_alive(g, h), "entity must be alive")
	assert(.Star not_in g.entities[h.idx].sig, "entity already has star component")
	g.entities[h.idx].star = c
	g.entities[h.idx].sig += {.Star}
}

entity_add_body :: proc(g: ^Game, h: Entity_Handle, c: Body_Component) {
	assert(entity_is_alive(g, h), "entity must be alive")
	assert(.Body not_in g.entities[h.idx].sig, "entity already has body component")
	g.entities[h.idx].body = c
	g.entities[h.idx].sig += {.Body}
}

entity_add_ring :: proc(g: ^Game, h: Entity_Handle, c: Ring_Component) {
	assert(entity_is_alive(g, h), "entity must be alive")
	assert(.Ring not_in g.entities[h.idx].sig, "entity already has ring component")
	g.entities[h.idx].ring = c
	g.entities[h.idx].sig += {.Ring}
}

entity_is_alive :: proc(g: ^Game, h: Entity_Handle) -> bool {
	if h.gen == 0 || h.idx >= g.entities_count {
		return false
	}
	return g.entities[h.idx].alive && g.entities[h.idx].gen == h.gen
}

entity_free :: proc(g: ^Game, h: Entity_Handle) {
	if !entity_is_alive(g, h) {
		return
	}

	g.entities[h.idx].alive = false
	g.entities[h.idx].sig = {}

	next_gen := g.entities[h.idx].gen + 1
	if next_gen == 0 {
		next_gen = 1
	}
	g.entities[h.idx].gen = next_gen

	assert(g.free_entities_count < MAX_ENTITIES, "free entity list overflow")
	g.free_entities[g.free_entities_count] = h.idx
	g.free_entities_count += 1
}

entity_queue_destroy :: proc(g: ^Game, handle: Entity_Handle) {
	assert(g.lifecycle_events_count < MAX_LIFECYCLE_EVENTS, "lifecycle event queue overflow")
	g.lifecycle_events[g.lifecycle_events_count] = Event_DestroyEntity {
		handle = handle,
	}
	g.lifecycle_events_count += 1
}
