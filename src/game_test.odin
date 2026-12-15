#+test
package main

import "core:testing"

@(test)
test_game_paused_flushes_lifecycle_without_stepping :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	body_spawn(g, .Comet, {6.0, 0.0}, {0.0, 2.0})
	sys_lifecycle(g)
	body_idx := g.entities_count - 1

	g.status = .Paused
	initial_alive := utils_test_active_entity_count(g)

	entity_queue_create(g, Entity{sig = {.Body}, pos = {50, 0}})
	game_step_frame(g, 0.1)

	testing.expect_value(t, g.dt, 0.0)
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive + 1)
	testing.expect_value(t, g.entities[body_idx].pos, Vec2{6.0, 0.0})
	testing.expect_value(t, g.entities[body_idx].vel, Vec2{0.0, 2.0})
}

@(test)
test_game_steps_physics_with_raw_dt :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.status = .Playing

	body_spawn(g, .Comet, {6.0, 0.0}, {0.0, 2.0})
	game_step_frame(g, 0.016)

	idx := g.entities_count - 1
	testing.expect_value(t, g.dt, 0.016)
	testing.expect(t, g.entities[idx].pos.x < 6.0, "gravity should pull body inward on raw step")
	testing.expect(t, g.entities[idx].pos.y > 0.0, "velocity should advance body along y")
}

@(test)
test_game_clamps_frame_dt :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.status = .Playing

	game_step_frame(g, -1.0)
	testing.expect_value(t, g.dt, 0.0)

	body_spawn(g, .Comet, {6.0, 0.0}, {0.0, 2.0})
	// Huge spike (e.g. debugger pause): clamped to MAX_FRAME_DT
	game_step_frame(g, 10.0)
	idx := g.entities_count - 1
	testing.expect_value(t, g.dt, MAX_FRAME_DT)
	testing.expect(
		t,
		g.entities[idx].pos.y < 1.0,
		"clamped frame dt should prevent huge single-frame jumps",
	)
}
