#+test
package main

utils_test_active_entity_count :: proc(g: ^Game) -> u32 {
	count: u32 = 0
	for i in 0 ..< g.entities_count {
		if g.entities[i].sig != {} {
			count += 1
		}
	}
	return count
}
