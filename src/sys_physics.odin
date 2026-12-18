package main

import "core:math"
import "core:math/linalg"

sys_physics :: proc(g: ^Game) {
	assert(g.dt >= 0.0, "frame dt must be non-negative")
	count := g.entities_count

	// Pass 1: compute gravitational acceleration a(t) from start-of-frame positions.
	for i in 0 ..< count {
		if .Physics not_in g.entities[i].sig || g.entities[i].physics.fixed {
			continue
		}
		sys_physics_apply_gravity(g, i)
	}

	// Pass 2: advance velocity and position (Semi-Implicit Euler), collide, and cull.
	for i in 0 ..< count {
		if .Physics not_in g.entities[i].sig || g.entities[i].physics.fixed {
			continue
		}

		pos := g.entities[i].physics.pos
		vel := g.entities[i].physics.vel + g.entities[i].physics.acc * g.dt
		new_pos := pos + vel * g.dt
		g.entities[i].physics.vel = vel
		g.entities[i].physics.pos = new_pos

		hits := sys_physics_check_collision(g, i)
		if .Star in hits || utils_physics_out_of_bounds(new_pos) {
			entity_queue_destroy(g, Entity_Handle{idx = i, gen = g.entities[i].gen})
		}
	}
}

sys_physics_apply_gravity :: proc(g: ^Game, self_idx: u32) {
	pos := g.entities[self_idx].physics.pos
	acc := Vec2{0, 0}

	for j in 0 ..< g.entities_count {
		if j == self_idx {
			continue
		}

		sig := g.entities[j].sig
		if .Physics not_in sig {
			continue
		}

		delta := g.entities[j].physics.pos - pos
		dist_sq := linalg.dot(delta, delta)
		if .Star in sig {
			assert(dist_sq > 0.0, "body position coincides with star center")
		} else if dist_sq <= 1e-12 {
			continue
		}

		dist := math.sqrt(dist_sq)
		acc += delta * (GRAVITY_G * g.entities[j].physics.mass / (dist_sq * dist))
	}

	g.entities[self_idx].physics.acc = acc
}

sys_physics_check_collision :: proc(g: ^Game, entity_id: u32) -> Entity_Signature {
	pos := g.entities[entity_id].physics.pos
	radius := g.entities[entity_id].physics.radius
	hits: Entity_Signature

	for j in 0 ..< g.entities_count {
		if j == entity_id {
			continue
		}
		sig := g.entities[j].sig
		if .Physics not_in sig {
			continue
		}

		delta := pos - g.entities[j].physics.pos
		hit_r := g.entities[j].physics.radius + radius
		if linalg.dot(delta, delta) <= hit_r * hit_r {
			hits += sig
		}
	}
	return hits
}
