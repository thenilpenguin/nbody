package main

import rl "vendor:raylib"

rl_from_vec2 :: proc(v: Vec2) -> rl.Vector2 {
	return rl.Vector2{f32(v.x), f32(v.y)}
}

rl_to_vec2 :: proc(v: rl.Vector2) -> Vec2 {
	return Vec2{f64(v.x), f64(v.y)}
}
