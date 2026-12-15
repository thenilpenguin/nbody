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

	if g.world.free_entities_count > 0 {
		g.world.free_entities_count -= 1
		idx = g.world.free_entities[g.world.free_entities_count]
	} else {
		assert(g.world.entities_count < MAX_ENTITIES, "entity pool exhausted")
		idx = g.world.entities_count
		g.world.entities_count += 1
	}

	gen := g.world.entities[idx].gen
	if gen == 0 {
		gen = 1
	}

	e := entity
	e.gen = gen
	e.prev_pos = e.pos
	g.world.entities[idx] = e
	g.world.alive_count += 1

	return Entity_Handle{idx = idx, gen = gen}
}

entity_is_alive :: proc(g: ^Game, h: Entity_Handle) -> bool {
	if h.gen == 0 || h.idx >= g.world.entities_count {
		return false
	}
	return g.world.entities[h.idx].gen == h.gen && g.world.entities[h.idx].sig != {}
}

entity_free :: proc(g: ^Game, h: Entity_Handle) {
	if !entity_is_alive(g, h) {
		return
	}

	g.world.entities[h.idx].sig = {}

	next_gen := g.world.entities[h.idx].gen + 1
	if next_gen == 0 {
		next_gen = 1
	}
	g.world.entities[h.idx].gen = next_gen

	assert(g.world.free_entities_count < MAX_ENTITIES, "free entity list overflow")
	g.world.free_entities[g.world.free_entities_count] = h.idx
	g.world.free_entities_count += 1

	assert(g.world.alive_count > 0, "alive entity count underflow")
	g.world.alive_count -= 1
}
