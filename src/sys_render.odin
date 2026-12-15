package main

import rl "vendor:raylib"

sys_render :: proc(g: ^Game) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	rl.BeginMode2D(g.camera)

	for i in 0 ..< g.world.entities_count {
		sig := g.world.entities[i].sig
		if sig == {} {
			continue
		}

		if .Star in sig {
			pos := sys_render_entity_pos(g, i)
			rl.DrawCircleV(rl_from_vec2(pos), f32(g.world.entities[i].radius), rl.GOLD)
		}

		if .Ring in sig {
			ring := g.world.entities[i].ring
			assert(entity_is_alive(g, ring.parent_star), "ring parent star must be alive")
			center := sys_render_entity_pos(g, ring.parent_star.idx)
			rl.DrawCircleLinesV(rl_from_vec2(center), f32(ring.orbital_radius), rl.SKYBLUE)
		}

		if .Body in sig {
			pos := sys_render_entity_pos(g, i)
			rl.DrawCircleV(rl_from_vec2(pos), f32(g.world.entities[i].radius), rl.RAYWHITE)
		}
	}

	rl.EndMode2D()
	rl.EndDrawing()
}

sys_render_entity_pos :: proc(g: ^Game, idx: u32) -> Vec2 {
	pos := g.world.entities[idx].pos
	if .Physics in g.world.entities[idx].sig {
		prev := g.world.entities[idx].prev_pos
		return prev + (pos - prev) * g.world.clock.alpha
	}
	return pos
}
