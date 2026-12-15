#+test
package main

import "core:testing"

@(test)
test_sys_lifecycle_create_and_destroy :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	world_queue_create(g, Entity{
		sig  = {.Physics, .Body},
		pos  = {120.0, -45.0},
		mass = 10.0,
	})
	sys_lifecycle(g)

	testing.expect_value(t, g.world.alive_count, u32(1))
	testing.expect_value(t, g.world.entities_count, u32(1))
	testing.expect_value(t, g.world.lifecycle_events_count, u32(0))

	h := Entity_Handle{idx = 0, gen = g.world.entities[0].gen}
	testing.expect(t, entity_is_alive(g, h), "created entity should be alive")
	testing.expect_value(t, g.world.entities[0].prev_pos, Vec2{120.0, -45.0})

	// Duplicate destroy in the same flush should safely decrement alive_count once
	world_queue_destroy(g, h)
	world_queue_destroy(g, h)
	sys_lifecycle(g)

	testing.expect_value(t, g.world.alive_count, u32(0))
	testing.expect(t, !entity_is_alive(g, h), "destroyed entity handle should no longer be alive")
}

@(test)
test_sys_lifecycle_slot_reuse_and_generation :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	world_queue_create(g, Entity{sig = {.Body}, pos = {10, 20}})
	sys_lifecycle(g)

	stale := Entity_Handle{idx = 0, gen = g.world.entities[0].gen}
	world_queue_destroy(g, stale)
	sys_lifecycle(g)

	// Next create should recycle slot 0 with an incremented generation
	world_queue_create(g, Entity{sig = {.Body}, pos = {30, 40}})
	sys_lifecycle(g)

	testing.expect_value(t, g.world.entities_count, u32(1))
	testing.expect_value(t, g.world.alive_count, u32(1))
	testing.expect(t, !entity_is_alive(g, stale), "stale handle must remain invalid after slot reuse")

	fresh := Entity_Handle{idx = 0, gen = g.world.entities[0].gen}
	testing.expect(t, fresh.gen != stale.gen, "generation must increment on slot reuse")
	testing.expect(t, entity_is_alive(g, fresh), "fresh handle should be alive")

	// Destroying with the stale handle must not affect the new entity
	world_queue_destroy(g, stale)
	sys_lifecycle(g)
	testing.expect(t, entity_is_alive(g, fresh), "stale destroy must not kill recycled slot")
}
