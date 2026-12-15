package main

import "core:math"
import "core:math/linalg"

sys_physics :: proc(g: ^Game) {
	assert(g.dt >= 0.0, "frame dt must be non-negative")
	count := g.entities_count

	// Pass 1: compute gravitational acceleration a(t) from start-of-frame positions.
	for i in 0 ..< count {
		if .Physics not_in g.entities[i].sig {
			continue
		}
		sys_physics_apply_gravity(g, i)
	}

	// Pass 2: advance velocity and position (Semi-Implicit Euler), collide, and cull.
	for i in 0 ..< count {
		if .Physics not_in g.entities[i].sig {
			continue
		}

		pos := g.entities[i].pos
		vel := g.entities[i].vel + g.entities[i].acc * g.dt
		new_pos := pos + vel * g.dt
		g.entities[i].vel = vel
		g.entities[i].pos = new_pos

		hits := sys_physics_check_collision(g, i)
		if .Star in hits || utils_physics_out_of_bounds(new_pos) {
			entity_queue_destroy(g, Entity_Handle{idx = i, gen = g.entities[i].gen})
		}
	}
}

sys_physics_apply_gravity :: proc(g: ^Game, self_idx: u32) {
	pos := g.entities[self_idx].pos
	acc := Vec2{0, 0}

	for j in 0 ..< g.entities_count {
		if j == self_idx {
			continue
		}

		sig := g.entities[j].sig
		if sig == {} {
			continue
		}

		is_star := .Star in sig
		is_physics := .Physics in sig
		if !is_star && !is_physics {
			continue
		}

		delta := g.entities[j].pos - pos
		dist_sq := linalg.dot(delta, delta)
		if is_star {
			assert(dist_sq > 0.0, "body position coincides with star center")
		} else if dist_sq <= 1e-12 {
			continue
		}

		dist := math.sqrt(dist_sq)
		acc += delta * (GRAVITY_G * g.entities[j].mass / (dist_sq * dist))
	}

	g.entities[self_idx].acc = acc
}

sys_physics_check_collision :: proc(g: ^Game, entity_id: u32) -> Entity_Signature {
	pos := g.entities[entity_id].pos
	radius := g.entities[entity_id].radius
	hits: Entity_Signature

	for j in 0 ..< g.entities_count {
		if j == entity_id {
			continue
		}
		sig := g.entities[j].sig
		if sig & {.Star, .Body, .Physics} == {} {
			continue
		}

		delta := pos - g.entities[j].pos
		hit_r := g.entities[j].radius + radius
		if linalg.dot(delta, delta) <= hit_r * hit_r {
			hits += sig
		}
	}
	return hits
}
