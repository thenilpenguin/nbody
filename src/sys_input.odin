package main

import rl "vendor:raylib"

sys_input :: proc(g: ^Game) {
	wheel := rl.GetMouseWheelMove()
	if wheel != 0 {
		camera_zoom(g, wheel)
	}

	if rl.IsKeyPressed(.SPACE) {
		input_toggle_pause(g)
	}

	mouse_pos := utils_rl_to_vec2(rl.GetScreenToWorld2D(rl.GetMousePosition(), g.camera))
	if rl.IsMouseButtonPressed(.LEFT) {
		launcher_begin(g, mouse_pos)
	}
	if g.launcher.aiming {
		if rl.IsMouseButtonPressed(.RIGHT) {
			launcher_cancel(g)
		} else if rl.IsMouseButtonReleased(.LEFT) {
			launcher_release(g, mouse_pos)
		} else if rl.IsMouseButtonDown(.LEFT) {
			launcher_update(g, mouse_pos)
		}
	}
}
