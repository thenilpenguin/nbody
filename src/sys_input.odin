package main

import rl "vendor:raylib"

sys_input :: proc(g: ^Game) {
	wheel := rl.GetMouseWheelMove()
	if wheel != 0 {
		camera_zoom(g, wheel)
	}
}
