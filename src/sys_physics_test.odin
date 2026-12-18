#+test
package main

import "core:math"
import "core:math/linalg"
import "core:testing"

@(test)
test_sys_physics_circular_orbit_conserves_radius_and_energy :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.dt = 1.0 / 120.0
	r0 := 6.0
	v0 := math.sqrt(GRAVITY_G * STAR_SHIFT1_MASS / r0)
	h := body_spawn(g, .Comet, {r0, 0.0}, {0.0, v0})
	idx := h.idx
	e0 := 0.5 * v0 * v0 - GRAVITY_G * STAR_SHIFT1_MASS / r0

	max_dr := 0.0
	max_de := 0.0
	for _ in 0 ..< 1600 {
		sys_physics(g)
		sys_lifecycle(g)
		pos := g.entities[idx].physics.pos
		vel := g.entities[idx].physics.vel
		r := linalg.length(pos)
		e := 0.5 * linalg.dot(vel, vel) - GRAVITY_G * STAR_SHIFT1_MASS / r
		max_dr = max(max_dr, math.abs(r - r0))
		max_de = max(max_de, math.abs(e - e0))
	}

	testing.expect(t, entity_is_alive(g, h), "orbiting comet should remain alive")
	testing.expect_value(t, g.entities[g.stars[0]].physics.pos, Vec2{0.0, 0.0})
	testing.expect(t, max_dr < 2e-2, "circular orbit radius should stay bounded")
	testing.expect(t, max_de < 2e-4, "specific orbital energy should stay bounded")
}

@(test)
test_sys_physics_star_impact_destroys_body :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.dt = 1.0 / 120.0
	initial_alive := utils_test_active_entity_count(g)
	h := body_spawn(g, .Comet, {2.0, 0.0}, {0.0, 0.0})

	for _ in 0 ..< 500 {
		sys_physics(g)
		sys_lifecycle(g)
		if !entity_is_alive(g, h) {
			break
		}
	}

	testing.expect(t, !entity_is_alive(g, h), "falling comet should be destroyed on star impact")
	testing.expect_value(t, utils_test_active_entity_count(g), initial_alive)
}

@(test)
test_sys_physics_out_of_bounds_culling :: proc(t: ^testing.T) {
	testing.expect_value(t, f64(OUT_OF_BOUNDS_RADIUS), 36.0)

	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.dt = 1.0 / 120.0
	// Bound, inbound body already past OUT_OF_BOUNDS_RADIUS must still be culled.
	bound_outside := body_spawn(g, .Comet, {36.5, 0.0}, {-0.1, 0.0})
	// Fast, unbound body still inside OUT_OF_BOUNDS_RADIUS must survive.
	fast_inside := body_spawn(g, .Comet, {30.0, 0.0}, {10.0, 0.0})

	for _ in 0 ..< 10 {
		sys_physics(g)
		sys_lifecycle(g)
	}

	testing.expect(
		t,
		!entity_is_alive(g, bound_outside),
		"bound inbound body past OUT_OF_BOUNDS_RADIUS should be culled",
	)
	testing.expect(
		t,
		entity_is_alive(g, fast_inside),
		"fast unbound body inside OUT_OF_BOUNDS_RADIUS should survive",
	)
	testing.expect(
		t,
		linalg.length(g.entities[fast_inside.idx].physics.pos) <= OUT_OF_BOUNDS_RADIUS,
		"surviving body should still be inside bounds",
	)

	// Without any star: exact boundary survives, past boundary is culled.
	g_starless := new(Game)
	defer free(g_starless)
	g_starless.dt = 1.0 / 120.0

	outside_starless := body_spawn(g_starless, .Comet, {36.1, 0.0}, {0.0, 0.0})
	sys_physics(g_starless)
	sys_lifecycle(g_starless)
	testing.expect(
		t,
		!entity_is_alive(g_starless, outside_starless),
		"body past OUT_OF_BOUNDS_RADIUS should be culled without any star",
	)

	boundary_starless := body_spawn(g_starless, .Comet, {36.0, 0.0}, {0.0, 0.0})
	sys_physics(g_starless)
	sys_lifecycle(g_starless)
	testing.expect(
		t,
		entity_is_alive(g_starless, boundary_starless),
		"body at exact OUT_OF_BOUNDS_RADIUS should survive",
	)
}

@(test)
test_sys_physics_two_body_nbody_gravity :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)
	g.dt = 1.0 / 120.0

	m1 := 2000.0
	m2 := 500.0
	total_mass := m1 + m2
	sep := 5.0

	p1 := Vec2{-sep * (m2 / total_mass), 0.0}
	p2 := Vec2{sep * (m1 / total_mass), 0.0}
	v_rel := 0.8 * math.sqrt(GRAVITY_G * total_mass / sep)
	v1 := Vec2{0.0, -v_rel * (m2 / total_mass)}
	v2 := Vec2{0.0, v_rel * (m1 / total_mass)}

	h1 := entity_create(g)
	entity_add_physics(g, h1, Physics_Component{pos = p1, vel = v1, mass = m1, radius = 0.15})
	entity_add_body(g, h1, Body_Component{tier = .Comet})

	h2 := entity_create(g)
	entity_add_physics(g, h2, Physics_Component{pos = p2, vel = v2, mass = m2, radius = 0.15})
	entity_add_body(g, h2, Body_Component{tier = .Comet})

	idx1 := h1.idx
	idx2 := h2.idx

	e0 :=
		0.5 * m1 * linalg.dot(v1, v1) +
		0.5 * m2 * linalg.dot(v2, v2) -
		GRAVITY_G * m1 * m2 / linalg.length(p2 - p1)

	sys_physics(g)
	sys_lifecycle(g)

	testing.expect(
		t,
		g.entities[idx1].physics.acc.x > 0.0 && g.entities[idx1].physics.vel.x > 0.0,
		"heavy body should accelerate toward lighter body",
	)
	testing.expect(
		t,
		g.entities[idx2].physics.acc.x < 0.0 && g.entities[idx2].physics.vel.x < 0.0,
		"lighter body should accelerate toward heavy body",
	)

	max_rel_de := 0.0
	for _ in 0 ..< 1800 {
		sys_physics(g)
		sys_lifecycle(g)
		pos1 := g.entities[idx1].physics.pos
		pos2 := g.entities[idx2].physics.pos
		vel1 := g.entities[idx1].physics.vel
		vel2 := g.entities[idx2].physics.vel
		e :=
			0.5 * m1 * linalg.dot(vel1, vel1) +
			0.5 * m2 * linalg.dot(vel2, vel2) -
			GRAVITY_G * m1 * m2 / linalg.length(pos2 - pos1)
		max_rel_de = max(max_rel_de, math.abs(e - e0) / math.abs(e0))
	}

	testing.expect(
		t,
		entity_is_alive(g, h1) && entity_is_alive(g, h2),
		"orbiting pair should remain alive",
	)

	pos1 := g.entities[idx1].physics.pos
	pos2 := g.entities[idx2].physics.pos
	vel1 := g.entities[idx1].physics.vel
	vel2 := g.entities[idx2].physics.vel

	momentum := m1 * vel1 + m2 * vel2
	com := (m1 * pos1 + m2 * pos2) / total_mass

	testing.expect(t, linalg.length(momentum) < 1e-12, "total linear momentum should be conserved")
	testing.expect(t, linalg.length(com) < 1e-12, "center of mass should remain stationary")
	testing.expect(t, max_rel_de < 5e-3, "total mechanical energy should stay bounded")
}

@(test)
test_sys_physics_coincident_bodies_safe :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)
	g.dt = 1.0 / 120.0
	handles := [3]Entity_Handle {
		body_spawn(g, .Comet, {6.0, 0.0}, {0.0, 0.0}),
		body_spawn(g, .Comet, {6.0, 0.0}, {0.0, 0.0}),
		body_spawn(g, .Comet, {6.0, 1e-7}, {0.0, 0.0}),
	}

	for _ in 0 ..< 10 {
		sys_physics(g)
		sys_lifecycle(g)
	}

	for h in handles {
		testing.expect(t, entity_is_alive(g, h), "coincident bodies should remain alive")
		p := g.entities[h.idx].physics
		testing.expect(t, !math.is_nan(p.pos.x) && !math.is_inf(p.pos.x), "pos.x must be finite")
		testing.expect(t, !math.is_nan(p.pos.y) && !math.is_inf(p.pos.y), "pos.y must be finite")
		testing.expect(t, !math.is_nan(p.vel.x) && !math.is_inf(p.vel.x), "vel.x must be finite")
		testing.expect(t, !math.is_nan(p.vel.y) && !math.is_inf(p.vel.y), "vel.y must be finite")
		testing.expect(t, !math.is_nan(p.acc.x) && !math.is_inf(p.acc.x), "acc.x must be finite")
		testing.expect(t, !math.is_nan(p.acc.y) && !math.is_inf(p.acc.y), "acc.y must be finite")
	}
}
