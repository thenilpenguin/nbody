package main

import rl "vendor:raylib"

Game_Status :: enum {
	Playing,
	Paused,
	Exit,
}

Game :: struct {
	world:  World,
	status: Game_Status,
	camera: rl.Camera2D,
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
	world_init(g)
	camera_init(g)

	return g
}

game_free :: proc(g: ^Game) {
	free(g)
	rl.CloseWindow()
}

game_run :: proc(g: ^Game) {
	sys_input(g)
	world_step_frame(g, f64(rl.GetFrameTime()))
	sys_render(g)

	if rl.WindowShouldClose() {
		g.status = .Exit
	}
}
