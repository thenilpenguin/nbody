package main

import rl "vendor:raylib"

Game_Status :: enum {
	Playing,
	Paused,
	Exit,
}

Game :: struct {
	entities:               #soa[MAX_ENTITIES]Entity,
	entities_count:         u32,
	free_entities:          [MAX_ENTITIES]u32,
	free_entities_count:    u32,
	stars:                  [MAX_STARS]u32,
	stars_count:            u32,
	lifecycle_events:       [MAX_LIFECYCLE_EVENTS]Event_Lifecycle,
	lifecycle_events_count: u32,
	dt:                     f64,
	status:                 Game_Status,
	camera:                 rl.Camera2D,
	launcher:               Launcher,
}

Game_InitParams :: struct {
	w: i32,
	h: i32,
}

game_init :: proc(params: Game_InitParams) -> ^Game {
	rl.SetTraceLogLevel(rl.TraceLogLevel.WARNING)
	rl.SetConfigFlags({.MSAA_4X_HINT, .WINDOW_UNDECORATED})
	rl.InitWindow(params.w, params.h, "nbody")
	rl.SetExitKey(.KEY_NULL)

	g := new(Game)
	game_init_state(g)
	camera_init(g)

	return g
}

game_init_state :: proc(g: ^Game) {
	star := entity_create(g)
	entity_add_physics(
		g,
		star,
		Physics_Component {
			pos = {0, 0},
			mass = STAR_SHIFT1_MASS,
			radius = STAR_RADIUS,
			fixed = true,
		},
	)
	entity_add_star(
		g,
		star,
		Star_Component {
			reserve = STAR_SHIFT1_RESERVE,
			max_reserve = STAR_SHIFT1_RESERVE,
			rpm = STAR_SHIFT1_OMEGA,
			max_rpm = STAR_SHIFT1_OMEGA,
		},
	)
	g.stars[g.stars_count] = star.idx
	g.stars_count += 1

	ring := entity_create(g)
	entity_add_ring(
		g,
		ring,
		Ring_Component {
			parent_star = star,
			orbital_radius = RING_RADIUS,
			band_width = RING_WIDTH,
			drag_tuning = 0.5,
		},
	)
}

game_free :: proc(g: ^Game) {
	free(g)
	rl.CloseWindow()
}

game_run :: proc(g: ^Game) {
	g.dt = clamp(f64(rl.GetFrameTime()), 0.0, MAX_FRAME_DT)

	sys_input(g)
	sys_physics(g)
	sys_lifecycle(g)
	sys_render(g)

	if rl.WindowShouldClose() {
		g.status = .Exit
	}
}
