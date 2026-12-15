package main

Entity_Handle :: struct {
	idx: u32,
	gen: u32,
}

Event_CreateEntity :: struct {
	entity: Entity,
}

Event_DestroyEntity :: struct {
	handle: Entity_Handle,
}

Event_Lifecycle :: union {
	Event_CreateEntity,
	Event_DestroyEntity,
}

entity_create :: proc(g: ^Game, entity: Entity) -> Entity_Handle {
	assert(entity.sig != {}, "entity must have at least one component")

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

	e := entity
	e.gen = gen
	g.entities[idx] = e

	return Entity_Handle{idx = idx, gen = gen}
}

entity_is_alive :: proc(g: ^Game, h: Entity_Handle) -> bool {
	if h.gen == 0 || h.idx >= g.entities_count {
		return false
	}
	return g.entities[h.idx].gen == h.gen && g.entities[h.idx].sig != {}
}

entity_free :: proc(g: ^Game, h: Entity_Handle) {
	if !entity_is_alive(g, h) {
		return
	}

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

entity_queue_create :: proc(g: ^Game, entity: Entity) {
	assert(g.lifecycle_events_count < MAX_LIFECYCLE_EVENTS, "lifecycle event queue overflow")
	g.lifecycle_events[g.lifecycle_events_count] = Event_CreateEntity {
		entity = entity,
	}
	g.lifecycle_events_count += 1
}

entity_queue_destroy :: proc(g: ^Game, handle: Entity_Handle) {
	assert(g.lifecycle_events_count < MAX_LIFECYCLE_EVENTS, "lifecycle event queue overflow")
	g.lifecycle_events[g.lifecycle_events_count] = Event_DestroyEntity {
		handle = handle,
	}
	g.lifecycle_events_count += 1
}
