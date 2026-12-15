package main

import "core:math/linalg"

utils_physics_out_of_bounds :: proc(pos: Vec2) -> bool {
	return linalg.dot(pos, pos) > OUT_OF_BOUNDS_RADIUS * OUT_OF_BOUNDS_RADIUS
}
