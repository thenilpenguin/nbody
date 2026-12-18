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

body_spawn :: proc(g: ^Game, tier: Body_Tier, pos: Vec2, vel: Vec2) -> Entity_Handle {
	def := body_def(tier)
	h := entity_create(g)
	entity_add_physics(
		g,
		h,
		Physics_Component{pos = pos, vel = vel, mass = def.mass, radius = def.radius},
	)
	entity_add_body(g, h, Body_Component{tier = tier})
	return h
}
