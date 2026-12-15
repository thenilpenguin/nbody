#+test
package main

import "core:math"
import "core:math/linalg"
import "core:testing"

@(test)
test_launcher_slingshot_spawns_body_opposite_drag :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	initial_alive := utils_test_active_entity_count(g)

	launcher_begin(g, {6.0, 0.0})
	testing.expect(t, g.launcher.aiming, "launcher should enter aiming state")

	launcher_update(g, {6.0, -2.0})
	launcher_release(g, {6.0, -2.0})
	sys_lifecycle(g)

	testing.expect(t, !g.launcher.aiming, "launcher should exit aiming state after release")
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive + 1)

	idx := g.entities_count - 1
	e := g.entities[idx]
	testing.expect_value(t, e.sig, Entity_Signature{.Physics, .Body})
	testing.expect_value(t, e.body.tier, Body_Tier.Comet)
	testing.expect_value(t, e.mass, 10.0)
	testing.expect_value(t, e.pos, Vec2{6.0, 0.0})

	expected_vy := 2.0 * LAUNCH_DRAG_SPEED_SCALE
	testing.expect(t, math.abs(e.vel.x) < 1e-9, "launched x velocity should be zero")
	testing.expect(
		t,
		math.abs(e.vel.y - expected_vy) < 1e-9,
		"launched y velocity should oppose drag",
	)
}

@(test)
test_launcher_clamps_max_speed :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	launcher_begin(g, {6.0, 0.0})
	launcher_release(g, {106.0, 0.0})
	sys_lifecycle(g)

	vel := g.entities[g.entities_count - 1].vel
	testing.expect(
		t,
		math.abs(linalg.length(vel) - LAUNCH_MAX_SPEED) < 1e-9,
		"launch speed must clamp to LAUNCH_MAX_SPEED",
	)
}

@(test)
test_launcher_tiny_drag_and_cancel_do_not_spawn :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	initial_alive := utils_test_active_entity_count(g)

	launcher_begin(g, {6.0, 0.0})
	launcher_release(g, {6.0, -LAUNCH_MIN_DRAG * 0.5})
	sys_lifecycle(g)
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive)

	launcher_begin(g, {6.0, 0.0})
	launcher_cancel(g)
	testing.expect(t, !g.launcher.aiming, "cancel should stop aiming")
	launcher_release(g, {6.0, -3.0})
	sys_lifecycle(g)
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive)
}

@(test)
test_launcher_blocks_spawn_inside_star :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	initial_alive := utils_test_active_entity_count(g)

	launcher_begin(g, {0.5, 0.0})
	testing.expect(t, !g.launcher.aiming, "launcher must not start inside star")
	launcher_release(g, {0.5, -3.0})
	sys_lifecycle(g)
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive)
}

@(test)
test_launcher_preview_trajectory_matches_physics_sim :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	initial_alive := utils_test_active_entity_count(g)

	launcher_begin(g, {6.0, 0.0})
	launcher_update(g, {6.0, -1.5})

	preview := launcher_preview_trajectory(g)
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive)
	testing.expect_value(t, preview.count, LAUNCH_PREVIEW_MAX_DOTS)
	testing.expect(t, preview.points[0].x < 6.0, "gravity should curve trajectory inward")

	launcher_release(g, {6.0, -1.5})
	sys_lifecycle(g)

	idx := g.entities_count - 1
	h := Entity_Handle {
		idx = idx,
		gen = g.entities[idx].gen,
	}

	g.dt = LAUNCH_PREVIEW_DT
	dot_idx := 0
	for step in 1 ..= LAUNCH_PREVIEW_STEPS {
		sys_physics(g)
		sys_lifecycle(g)
		testing.expect(
			t,
			entity_is_alive(g, h),
			"launched body should stay alive during preview window",
		)

		if step % LAUNCH_PREVIEW_DOT_INTERVAL == 0 {
			diff := linalg.length(g.entities[idx].pos - preview.points[dot_idx])
			testing.expect(t, diff < 1e-12, "preview dot must match real physics position")
			dot_idx += 1
		}
	}
	testing.expect_value(t, dot_idx, preview.count)
}

@(test)
test_launcher_preview_trajectory_stops_on_star_impact :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	launcher_begin(g, {2.5, 0.0})
	launcher_update(g, {3.5, 0.0})

	preview := launcher_preview_trajectory(g)
	testing.expect(
		t,
		preview.count > 0 && preview.count < LAUNCH_PREVIEW_MAX_DOTS,
		"impact preview should stop early",
	)

	last_pt := preview.points[preview.count - 1]
	hit_r := STAR_RADIUS + body_def(.Comet).radius
	testing.expect(
		t,
		linalg.length(last_pt) <= hit_r,
		"final preview point should lie inside impact radius",
	)
}

@(test)
test_launcher_preview_trajectory_stops_on_out_of_bounds :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)

	// Slow/bound trajectory crossing OUT_OF_BOUNDS_RADIUS (36.0) should stop early.
	launcher_begin(g, {35.5, 0.0})
	launcher_update(g, {34.8, 0.0})

	preview_slow := launcher_preview_trajectory(g)
	testing.expect(
		t,
		preview_slow.count > 0 && preview_slow.count < LAUNCH_PREVIEW_MAX_DOTS,
		"slow bound trajectory crossing OUT_OF_BOUNDS_RADIUS should stop early",
	)

	// Fast/unbound trajectory staying inside OUT_OF_BOUNDS_RADIUS should continue for full preview.
	launcher_begin(g, {6.0, 0.0})
	launcher_update(g, {3.2, 0.0})

	preview_fast := launcher_preview_trajectory(g)
	testing.expect_value(t, preview_fast.count, LAUNCH_PREVIEW_MAX_DOTS)
	last_r := linalg.length(preview_fast.points[preview_fast.count - 1])
	testing.expect(
		t,
		last_r > 25.0 && last_r <= OUT_OF_BOUNDS_RADIUS,
		"fast trajectory inside OUT_OF_BOUNDS_RADIUS should continue past old escape radius",
	)
}

@(test)
test_launcher_preview_trajectory_is_star_only :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	launcher_begin(g, {6.0, 0.0})
	launcher_update(g, {6.0, -1.5})

	preview_before := launcher_preview_trajectory(g)

	entity_queue_create(
		g,
		Entity{sig = {.Physics, .Body}, pos = {6.0, 2.0}, mass = 5000.0, radius = 0.5},
	)
	sys_lifecycle(g)

	preview_after := launcher_preview_trajectory(g)
	testing.expect_value(t, preview_after.count, preview_before.count)
	for i in 0 ..< preview_before.count {
		diff := linalg.length(preview_after.points[i] - preview_before.points[i])
		testing.expect(t, diff < 1e-12, "trajectory preview should ignore non-star physics bodies")
	}
}

@(test)
test_launcher_preview_trajectory_tiny_drag_is_empty :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	launcher_begin(g, {6.0, 0.0})
	launcher_update(g, {6.0, -LAUNCH_MIN_DRAG * 0.5})

	preview := launcher_preview_trajectory(g)
	testing.expect_value(t, preview.count, 0)
}
