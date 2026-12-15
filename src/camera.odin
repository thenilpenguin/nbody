package main

import "core:math"
import rl "vendor:raylib"

camera_init :: proc(g: ^Game) {
	g.camera = rl.Camera2D {
		offset = rl.Vector2{f32(rl.GetScreenWidth()) * 0.5, f32(rl.GetScreenHeight()) * 0.5},
		target = rl.Vector2{0, 0},
		zoom   = CAMERA_ZOOM_DEFAULT,
	}
}

camera_zoom :: proc(g: ^Game, wheel: f32) {
	g.camera.zoom = clamp(
		g.camera.zoom * math.pow(f32(CAMERA_ZOOM_STEP), wheel),
		CAMERA_ZOOM_MIN,
		CAMERA_ZOOM_MAX,
	)
}
