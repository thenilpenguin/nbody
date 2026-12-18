package main

import rl "vendor:raylib"

sys_render :: proc(g: ^Game) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	rl.BeginMode2D(g.camera)

	for i in 0 ..< g.entities_count {
		sig := g.entities[i].sig
		if sig == {} {
			continue
		}

		if .Star in sig {
			assert(.Physics in sig, "star must have physics component")
			pos := g.entities[i].physics.pos
			rl.DrawCircleV(utils_rl_from_vec2(pos), f32(g.entities[i].physics.radius), rl.GOLD)
		}

		if .Ring in sig {
			ring := g.entities[i].ring
			assert(entity_is_alive(g, ring.parent_star), "ring parent star must be alive")
			assert(
				.Physics in g.entities[ring.parent_star.idx].sig,
				"ring parent star must have physics component",
			)
			center := utils_rl_from_vec2(g.entities[ring.parent_star.idx].physics.pos)
			rl.DrawCircleLinesV(center, f32(ring.orbital_radius), rl.SKYBLUE)
			if ring.band_width > 0 {
				band_color := rl.Fade(rl.SKYBLUE, 0.45)
				half_band := f32(ring.band_width * 0.5)
				rl.DrawCircleLinesV(center, f32(ring.orbital_radius) - half_band, band_color)
				rl.DrawCircleLinesV(center, f32(ring.orbital_radius) + half_band, band_color)
			}
		}

		if .Body in sig {
			assert(.Physics in sig, "body must have physics component")
			pos := g.entities[i].physics.pos
			def := body_def(g.entities[i].body.tier)
			rl.DrawCircleV(utils_rl_from_vec2(pos), f32(g.entities[i].physics.radius), def.color)
		}
	}

	if g.launcher.aiming {
		sys_render_launcher(g)
	}

	rl.EndMode2D()
	rl.EndDrawing()
}

sys_render_launcher :: proc(g: ^Game) {
	def := body_def(g.launcher.selected_tier)
	origin := utils_rl_from_vec2(g.launcher.origin)
	drag := utils_rl_from_vec2(g.launcher.drag_pos)

	rl.DrawCircleV(origin, f32(def.radius), rl.Fade(def.color, 0.5))
	rl.DrawLineEx(origin, drag, 1.5 / g.camera.zoom, rl.GRAY)

	preview := launcher_preview_trajectory(g)
	if preview.count == 0 {
		return
	}

	dot_radius := 2.5 / g.camera.zoom
	for i in 0 ..< preview.count {
		rl.DrawCircleV(utils_rl_from_vec2(preview.points[i]), dot_radius, rl.LIME)
	}
}
