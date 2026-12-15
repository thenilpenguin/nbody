#+test
package main

import "core:math"
import "core:testing"

@(test)
test_world_paused_flushes_lifecycle_without_ticking :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	world_init(g)
	g.status = .Paused
	initial_alive := g.world.alive_count

	world_queue_create(g, Entity{sig = {.Body}, pos = {50, 0}})
	world_step_frame(g, 0.1)

	testing.expect_value(t, g.world.clock.tick, u64(0))
	testing.expect_value(t, g.world.clock.sim_time, 0.0)
	testing.expect_value(t, g.world.clock.accumulator, 0.0)
	testing.expect_value(t, g.world.alive_count, initial_alive + 1)
}

@(test)
test_world_time_scales_and_partial_carryover :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	world_init(g)
	g.status = .Playing

	// 1.0x for 1.5 * FIXED_DT -> 1 tick, 0.5 * FIXED_DT carried over (alpha = 0.5)
	world_set_time_scale(g, 1) // 1.0x
	world_step_frame(g, 1.5 * FIXED_DT)
	testing.expect_value(t, g.world.clock.tick, u64(1))
	testing.expect(t, math.abs(g.world.clock.alpha - 0.5) < 1e-9, "alpha should be 0.5 after 1.5 steps")

	// Another 0.5 * FIXED_DT -> completes tick 2 cleanly with 0 remainder
	world_step_frame(g, 0.5 * FIXED_DT)
	testing.expect_value(t, g.world.clock.tick, u64(2))
	testing.expect(t, math.abs(g.world.clock.alpha) < 1e-9, "alpha should return to 0 after completing step")

	// 0.5x for 2.0 * FIXED_DT -> 1 tick
	world_set_time_scale(g, 0) // 0.5x
	world_step_frame(g, 2.0 * FIXED_DT)
	testing.expect_value(t, g.world.clock.tick, u64(3))

	// 4.0x for 1.0 * FIXED_DT -> 4 ticks
	world_set_time_scale(g, 3) // 4.0x
	world_step_frame(g, 1.0 * FIXED_DT)
	testing.expect_value(t, g.world.clock.tick, u64(7))
}

@(test)
test_world_clamps_huge_frame_dt :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	world_init(g)
	g.status = .Playing
	world_set_time_scale(g, 3) // 4.0x

	// Huge spike (e.g. debugger pause): clamped to MAX_FRAME_DT and capped at MAX_STEPS_PER_FRAME
	world_step_frame(g, 10.0)
	testing.expect(t, g.world.clock.tick <= u64(MAX_STEPS_PER_FRAME), "tick count must be capped at MAX_STEPS_PER_FRAME")
	testing.expect(t, g.world.clock.alpha >= 0.0 && g.world.clock.alpha < 1.0, "alpha must remain in [0, 1)")
}
