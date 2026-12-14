package main

Entity_Id :: distinct u64

Component_Type :: enum {
	Static,
}

Entity_Signature :: bit_set[Component_Type]

Entity :: struct {
	sig: Entity_Signature,
}

entity_create :: proc(g: ^Game) -> Entity_Id {
	id: Entity_Id

	if g.free_entities_count > 0 {
		g.free_entities_count -= 1
		id = g.free_entities[g.free_entities_count]
	} else {
		id = Entity_Id(g.entities_count)
		g.entities_count += 1
	}

	g.entities[id] = {}

	return id
}

entity_free :: proc(g: ^Game, id: Entity_Id) {
	g.entities.sig[id] = {}
	g.free_entities[g.free_entities_count] = id
	g.free_entities_count += 1
}
