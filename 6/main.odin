package main

import "core:slice"
import "core:os"
import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:mem"
import "core:container/queue"

main :: proc() {
	data := os.read_entire_file("./data.txt", context.allocator) or_else panic("oops")
	defer delete(data)

	str := string(data)

	// i don't have to do this btw
	nodes_arena: mem.Arena
	nodes_data := make([]u8, mem.Megabyte)
	mem.arena_init(&nodes_arena, nodes_data)
	nodes_allocator := mem.arena_allocator(&nodes_arena)
	defer free_all(nodes_allocator)

	// our graph: keys are nodes, values are lists of connections
	nodes := make(map[int][dynamic]int)
	defer delete(nodes)

	max_node := 0
	outer: for line in strings.split_lines_iterator(&str) {
		l := strings.split(line, "-", context.temp_allocator)
		assert(len(l) == 2, "bad line")
		ends := strings.split(l[1], ",", context.temp_allocator)
		start := strconv.parse_int(l[0], 10) or_continue
		if start not_in nodes {
			if start > max_node {
				max_node = start
			}
			nodes[start] = make([dynamic]int, nodes_allocator)
		}
		for e in ends {
			end := strconv.parse_int(e, 10) or_continue outer
			if end not_in nodes {
				if end > max_node {
					max_node = end
				}
				nodes[end] = make([dynamic]int, nodes_allocator)
			}
			append(&nodes[start], end)
			append(&nodes[end], start)
		}
	}
	// look at me, manually managing my memory
	free_all(context.temp_allocator)

	distances_1 := make([]int, max_node)
	distances_2 := make([]int, max_node)

	// the solution will not be optimal, but at least there won't be memory leaks
	defer {
		delete(distances_1)
		delete(distances_2)
	}

	corners := [dynamic; 4]int{}
	for n, cons in nodes {
		if len(cons) == 2 {
			append(&corners, n)
		}
	}
	traversed := make(map[int]struct{})
	defer delete(traversed)

	bfs :: proc(
		nodes: ^map[int][dynamic]int, 
		traversed: ^map[int]struct{},
		distances: []int,
		start_node: int, 
	) {
		q: queue.Queue(int)
		queue.init(&q)
		defer queue.destroy(&q)
		queue.push_back(&q, start_node)

		for queue.len(q) > 0 {
			current_node := queue.pop_front(&q)
			current_distance := distances[current_node - 1]
			traversed[current_node] = {}
			for n in nodes[current_node][:] {
				if n not_in traversed {
					traversed[n] = {}
					distances[n - 1] = current_distance + 1
					queue.push(&q, n)
				}
			}
		}
	}
	c1 := corners[0]
	distances_1[c1 - 1] = 0
	bfs(&nodes, &traversed, distances_1, c1)
	clear(&traversed)

	c2 := corners[1]
	for i in 2..<len(corners) {
		if distances_1[corners[i] - 1] < distances_1[c2 - 1] {
			c2 = corners[i]
		}
	}
	distances_2[c2 - 1] = 0
	bfs(&nodes, &traversed, distances_2, c2)

	equidistant := make([dynamic][2]int)
	defer delete(equidistant)
	for n in nodes {
		if distances_1[n - 1] == distances_2[n - 1] {
			append(&equidistant, {n, distances_1[n - 1]})
		}
	}

	slice.sort_by(equidistant[:], proc(i, j: [2]int) -> bool {
		return i[1] < j[1]
	})
	fmt.println(equidistant[len(equidistant) / 2][0])
	
	// part 2
	positions := make([][2]int, max_node)
	defer delete(positions)
	positions[0] = {47, 30}
	positions[1] = {29, 59}
	positions[2] = {56, 35}

	// this is a distance between corners
	edge_length := distances_1[c2 - 1]

	// this is the position relative to the corner c1
	// x is towards the corner c2, y is away from these corners
	relative_positions := make([][2]int, max_node)
	defer delete(relative_positions)
	for &p, i in relative_positions {
		p.y = (distances_1[i] + distances_2[i] - edge_length) / 2
		p.x = distances_1[i] - p.y
	}
	// position delta, or absolute position of c1
	dp := [2]int{0, 0}

	/* 
	if swizzled {
		positions[i] = relative_positions[i].yx * rel.yx + dp
	}
	else {
		positions[i] = relative_positions[i] * rel + dp
	}
	*/
	rel := [2]int{0, 0}
	swizzled := false

	// the first 3 positions need to result in the same delta
	for i in 0..<8 {
		r: [2]int
		r.x = ((i & 1) == 0) ? 1 : -1
		r.y = ((i & 2) == 0) ? 1 : -1
		s := (i & 4) == 0

		dp1, dp2, dp3: [2]int
		if s {
			dp1 = positions[0] - relative_positions[0].yx * r.yx
			dp2 = positions[1] - relative_positions[1].yx * r.yx
			dp3 = positions[2] - relative_positions[2].yx * r.yx
		}
		else {
			dp1 = positions[0] - relative_positions[0] * r
			dp2 = positions[1] - relative_positions[1] * r
			dp3 = positions[2] - relative_positions[2] * r
		}
		if dp1 == dp2 && dp2 == dp3 {
			dp = dp1
			idx := 3
			for &p in positions[3:] {
				p = (s ? relative_positions[idx].yx * r.yx : relative_positions[idx] * r) + dp
				idx += 1
			}
		}
	}

	fmt.println(positions[2025])
	
}
