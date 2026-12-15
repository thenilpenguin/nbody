package main

import rl "vendor:raylib"

Body_Def :: struct {
	name:      string,
	mass:      f64,
	radius:    f64,
	base_cost: f64,
	color:     rl.Color,
}

@(rodata)
BODY_DEFS := [Body_Tier]Body_Def {
	.Comet = {name = "Comet", mass = 10.0, radius = 0.15, base_cost = 50.0, color = rl.RAYWHITE},
}

body_def :: proc(tier: Body_Tier) -> Body_Def {
	return BODY_DEFS[tier]
}

body_make_entity :: proc(tier: Body_Tier, pos: Vec2, vel: Vec2) -> Entity {
	def := body_def(tier)
	return Entity {
		sig = {.Physics, .Body},
		pos = pos,
		vel = vel,
		mass = def.mass,
		radius = def.radius,
		body = Body_Component{tier = tier},
	}
}

body_spawn :: proc(g: ^Game, tier: Body_Tier, pos: Vec2, vel: Vec2) {
	entity_queue_create(g, body_make_entity(tier, pos, vel))
}
