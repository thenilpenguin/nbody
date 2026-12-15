package main

Sim_Clock :: struct {
	accumulator:    f64,
	sim_time:       f64,
	alpha:          f64,
	tick:           u64,
	time_scale_idx: int,
}

World :: struct {
	entities:               #soa[MAX_ENTITIES]Entity,
	entities_count:         u32,
	alive_count:            u32,
	free_entities:          [MAX_ENTITIES]u32,
	free_entities_count:    u32,
	lifecycle_events:       [MAX_LIFECYCLE_EVENTS]Event_Lifecycle,
	lifecycle_events_count: u32,
	clock:                  Sim_Clock,
}

world_init :: proc(g: ^Game) {
	g.world.clock.time_scale_idx = 1

	star := entity_create(g, Entity{
		sig    = {.Star},
		pos    = {0, 0},
		mass   = 1000.0,
		radius = 40.0,
		star   = Star_Component{
			reserve     = 1000.0,
			max_reserve = 1000.0,
			rpm         = 1000.0,
			max_rpm     = 1000.0,
		},
	})

	entity_create(g, Entity{
		sig  = {.Ring},
		pos  = {0, 0},
		ring = Ring_Component{
			parent_star    = star,
			orbital_radius = 180.0,
			drag_tuning    = 0.5,
		},
	})
}

world_set_time_scale :: proc(g: ^Game, idx: int) {
	assert(idx >= 0 && idx < len(TIME_SCALES), "invalid time scale index")
	g.world.clock.time_scale_idx = idx
	if g.status == .Paused {
		g.status = .Playing
	}
}

world_current_time_scale :: proc(g: ^Game) -> f64 {
	if g.status != .Playing {
		return 0.0
	}
	return TIME_SCALES[g.world.clock.time_scale_idx]
}

world_queue_create :: proc(g: ^Game, entity: Entity) {
	assert(g.world.lifecycle_events_count < MAX_LIFECYCLE_EVENTS, "lifecycle event queue overflow")
	g.world.lifecycle_events[g.world.lifecycle_events_count] = Event_CreateEntity{entity = entity}
	g.world.lifecycle_events_count += 1
}

world_queue_destroy :: proc(g: ^Game, handle: Entity_Handle) {
	assert(g.world.lifecycle_events_count < MAX_LIFECYCLE_EVENTS, "lifecycle event queue overflow")
	g.world.lifecycle_events[g.world.lifecycle_events_count] = Event_DestroyEntity{handle = handle}
	g.world.lifecycle_events_count += 1
}

world_step_frame :: proc(g: ^Game, raw_dt: f64) {
	sys_lifecycle(g)

	dt := clamp(raw_dt, 0.0, MAX_FRAME_DT)
	if g.status == .Playing {
		g.world.clock.accumulator += dt * TIME_SCALES[g.world.clock.time_scale_idx]
	}

	steps := 0
	for g.world.clock.accumulator >= FIXED_DT && steps < MAX_STEPS_PER_FRAME {
		sys_lifecycle(g)
		g.world.clock.accumulator -= FIXED_DT
		g.world.clock.tick += 1
		g.world.clock.sim_time += FIXED_DT
		steps += 1
	}

	if steps == MAX_STEPS_PER_FRAME && g.world.clock.accumulator >= FIXED_DT {
		g.world.clock.accumulator = 0.0
	}

	g.world.clock.alpha = g.world.clock.accumulator / FIXED_DT
}
