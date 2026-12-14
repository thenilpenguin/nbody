package main

import rl "vendor:raylib"

Game_Status :: enum {
	Playing,
	Paused,
	Exit,
}

Game :: struct {
	entities_count:      u64,
	entities:            #soa[MAX_ENTITIES]Entity,
	free_entities_count: u64,
	free_entities:       [MAX_ENTITIES]Entity_Id,
	status:              Game_Status,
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
	rl.HideCursor()

	g := new(Game)

	return g
}

game_free :: proc(g: ^Game) {
	free(g)
	rl.CloseWindow()
}

game_run :: proc(g: ^Game) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)
	rl.EndDrawing()

	if rl.WindowShouldClose() {
		g.status = .Exit
	}
}
