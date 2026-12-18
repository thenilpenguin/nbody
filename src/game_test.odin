#+test
package main

import "core:testing"

@(test)
test_game_init_state_creates_star_and_ring :: proc(t: ^testing.T) {
	g := new(Game)
	defer free(g)

	game_init_state(g)

	testing.expect_value(t, utils_test_active_entity_count(g), u32(2))
	testing.expect_value(t, g.stars_count, u32(1))

	star_idx := g.stars[0]
	star := g.entities[star_idx]
	star_handle := Entity_Handle {
		idx = star_idx,
		gen = star.gen,
	}
	testing.expect(t, entity_is_alive(g, star_handle), "star should be alive")
	testing.expect_value(t, star.sig, Entity_Signature{.Physics, .Star})
	testing.expect(t, star.physics.fixed, "star physics should be fixed")
	testing.expect_value(t, star.physics.mass, STAR_SHIFT1_MASS)
	testing.expect_value(t, star.physics.radius, STAR_RADIUS)
	testing.expect_value(t, star.star.reserve, STAR_SHIFT1_RESERVE)

	ring_idx := star_idx + 1
	ring := g.entities[ring_idx]
	ring_handle := Entity_Handle {
		idx = ring_idx,
		gen = ring.gen,
	}
	testing.expect(t, entity_is_alive(g, ring_handle), "ring should be alive")
	testing.expect_value(t, ring.sig, Entity_Signature{.Ring})
	testing.expect_value(t, ring.ring.parent_star, star_handle)
	testing.expect_value(t, ring.ring.orbital_radius, RING_RADIUS)
	testing.expect_value(t, ring.ring.band_width, RING_WIDTH)
}
