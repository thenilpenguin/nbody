package main

import "core:math"
import "core:math/linalg"

Launcher :: struct {
	selected_tier: Body_Tier,
	aiming:        bool,
	origin:        Vec2,
	drag_pos:      Vec2,
}

Launcher_Preview :: struct {
	points: [LAUNCH_PREVIEW_MAX_DOTS]Vec2,
	count:  int,
}

launcher_can_spawn_at :: proc(g: ^Game, pos: Vec2) -> bool {
	body_r := body_def(g.launcher.selected_tier).radius
	for s in 0 ..< g.stars_count {
		star_idx := g.stars[s]
		delta := pos - g.entities[star_idx].physics.pos
		min_r := g.entities[star_idx].physics.radius + body_r
		if linalg.dot(delta, delta) <= min_r * min_r {
			return false
		}
	}
	return true
}

launcher_begin :: proc(g: ^Game, pos: Vec2) {
	if !launcher_can_spawn_at(g, pos) {
		return
	}
	g.launcher.aiming = true
	g.launcher.origin = pos
	g.launcher.drag_pos = pos
}

launcher_update :: proc(g: ^Game, pos: Vec2) {
	if !g.launcher.aiming {
		return
	}
	g.launcher.drag_pos = pos
}

launcher_cancel :: proc(g: ^Game) {
	g.launcher.aiming = false
}

launcher_preview_velocity :: proc(g: ^Game) -> Vec2 {
	pull := g.launcher.origin - g.launcher.drag_pos
	dist := linalg.length(pull)
	if dist < LAUNCH_MIN_DRAG {
		return {0, 0}
	}

	speed := min(dist * LAUNCH_DRAG_SPEED_SCALE, LAUNCH_MAX_SPEED)
	return (pull / dist) * speed
}

launcher_preview_trajectory :: proc(g: ^Game) -> Launcher_Preview {
	preview := Launcher_Preview{}
	vel := launcher_preview_velocity(g)
	if vel == {0, 0} {
		return preview
	}

	pos := g.launcher.origin
	radius := body_def(g.launcher.selected_tier).radius

	for step in 1 ..= LAUNCH_PREVIEW_STEPS {
		acc := Vec2{0, 0}
		for s in 0 ..< g.stars_count {
			star_idx := g.stars[s]
			delta := g.entities[star_idx].physics.pos - pos
			dist_sq := linalg.dot(delta, delta)
			assert(dist_sq > 0.0, "body position coincides with star center")
			dist := math.sqrt(dist_sq)
			acc += delta * (GRAVITY_G * g.entities[star_idx].physics.mass / (dist_sq * dist))
		}

		vel += acc * LAUNCH_PREVIEW_DT
		pos += vel * LAUNCH_PREVIEW_DT

		impacted := false
		for s in 0 ..< g.stars_count {
			star_idx := g.stars[s]
			delta := pos - g.entities[star_idx].physics.pos
			hit_r := g.entities[star_idx].physics.radius + radius
			if linalg.dot(delta, delta) <= hit_r * hit_r {
				impacted = true
				break
			}
		}

		if impacted {
			if preview.count < LAUNCH_PREVIEW_MAX_DOTS {
				preview.points[preview.count] = pos
				preview.count += 1
			} else {
				preview.points[LAUNCH_PREVIEW_MAX_DOTS - 1] = pos
			}
			break
		}

		if step % LAUNCH_PREVIEW_DOT_INTERVAL == 0 {
			assert(preview.count < LAUNCH_PREVIEW_MAX_DOTS, "preview dot buffer overflow")
			preview.points[preview.count] = pos
			preview.count += 1
		}

		if utils_physics_out_of_bounds(pos) {
			break
		}
	}

	return preview
}

launcher_release :: proc(g: ^Game, pos: Vec2) {
	if !g.launcher.aiming {
		return
	}
	g.launcher.drag_pos = pos
	vel := launcher_preview_velocity(g)
	g.launcher.aiming = false
	if vel != {0, 0} {
		body_spawn(g, g.launcher.selected_tier, g.launcher.origin, vel)
	}
}
