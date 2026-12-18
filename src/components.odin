package main

Vec2 :: [2]f64

Component_Type :: enum {
	Physics,
	Star,
	Body,
	Ring,
}

Entity_Signature :: bit_set[Component_Type]

Body_Tier :: enum {
	Comet,
}

Physics_Component :: struct {
	pos:    Vec2,
	vel:    Vec2,
	acc:    Vec2,
	mass:   f64,
	radius: f64,
	fixed:  bool,
}

Star_Component :: struct {
	reserve:         f64,
	max_reserve:     f64,
	rpm:             f64,
	max_rpm:         f64,
	instability:     f64,
	overdrive_timer: f64,
	cme_timer:       f64,
}

Body_Component :: struct {
	tier:       Body_Tier,
	pass_count: u32,
}

Ring_Component :: struct {
	parent_star:    Entity_Handle,
	orbital_radius: f64,
	band_width:     f64,
	drag_tuning:    f64,
	pulse_timer:    f64,
}

Entity :: struct {
	alive:   bool,
	sig:     Entity_Signature,
	gen:     u32,
	physics: Physics_Component,
	star:    Star_Component,
	body:    Body_Component,
	ring:    Ring_Component,
}
