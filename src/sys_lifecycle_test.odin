#+test
package main

import "core:testing"

@(test)
test_sys_lifecycle_create_and_destroy :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	h := entity_create(g)
	testing.expect(t, entity_is_alive(g, h), "created entity should be alive immediately")
	testing.expect_value(t, g.entities[h.idx].sig, Entity_Signature{})

	entity_add_physics(g, h, Physics_Component{pos = {120.0, -45.0}, mass = 10.0})
	entity_add_body(g, h, Body_Component{tier = .Comet})

	testing.expect_value(t, utils_test_active_entity_count(g), u32(1))
	testing.expect_value(t, g.entities_count, u32(1))
	testing.expect_value(t, g.entities[h.idx].sig, Entity_Signature{.Physics, .Body})
	testing.expect_value(t, g.entities[h.idx].physics.pos, Vec2{120.0, -45.0})

	// Duplicate destroy in the same flush should only free the slot once
	entity_queue_destroy(g, h)
	entity_queue_destroy(g, h)
	sys_lifecycle(g)

	testing.expect_value(t, utils_test_active_entity_count(g), u32(0))
	testing.expect_value(t, g.free_entities_count, u32(1))
	testing.expect_value(t, g.lifecycle_events_count, u32(0))
	testing.expect(t, !entity_is_alive(g, h), "destroyed entity handle should no longer be alive")
}

@(test)
test_sys_lifecycle_slot_reuse_and_generation :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	stale := entity_create(g)
	entity_add_physics(g, stale, Physics_Component{pos = {10, 20}})
	entity_add_body(g, stale, Body_Component{tier = .Comet})

	entity_queue_destroy(g, stale)
	sys_lifecycle(g)

	// Next create should recycle slot 0 with an incremented generation and zeroed components
	fresh := entity_create(g)

	testing.expect_value(t, fresh.idx, stale.idx)
	testing.expect_value(t, g.entities_count, u32(1))
	testing.expect_value(t, utils_test_active_entity_count(g), u32(1))
	testing.expect(
		t,
		!entity_is_alive(g, stale),
		"stale handle must remain invalid after slot reuse",
	)
	testing.expect(t, fresh.gen != stale.gen, "generation must increment on slot reuse")
	testing.expect(t, entity_is_alive(g, fresh), "fresh handle should be alive")
	testing.expect_value(t, g.entities[fresh.idx].sig, Entity_Signature{})
	testing.expect_value(t, g.entities[fresh.idx].physics.pos, Vec2{0, 0})

	// Destroying with the stale handle must not affect the new entity
	entity_queue_destroy(g, stale)
	sys_lifecycle(g)
	testing.expect(t, entity_is_alive(g, fresh), "stale destroy must not kill recycled slot")
}
