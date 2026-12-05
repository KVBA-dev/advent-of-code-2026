#+feature dynamic-literals

package main

import "core:os"
import "core:fmt"

main :: proc() {
	data := os.read_entire_file("./data.txt", context.allocator) or_else panic("oops")
	defer delete(data)

	str := string(data)

	calc_dist :: proc(start, end: rune, indices: map[rune]i32) -> i32 {
		start_idx := indices[start]
		end_idx := indices[end]
		dist := (end_idx - start_idx) % i32(len(indices))
		if dist <= 0 {
			dist += i32(len(indices))
		}
		return dist
	}
	letter_to_idx := map[rune]i32 {
		'r' = 0,
		'o' = 1,
		'y' = 2,
		'g' = 3,
		'b' = 4,
		'v' = 5,
	}
	defer delete(letter_to_idx)
	curr := 'r'
	distance: i32 = 0
	// part 1
	when false {
	for c in str {
		if c not_in letter_to_idx {
			break
		}
		distance += calc_dist(curr, c, letter_to_idx)
		curr = c
	}
	fmt.println(distance)
	}

	// part 2
	letter_count := make(map[rune]i32)
	defer delete(letter_count)
	big_loop: for c in str {
		switch c {
			case 'r', 'o', 'y', 'g', 'b', 'v':
			case:
				continue big_loop
		}
		count := letter_count[c] or_else 0
		letter_count[c] = count + 1
	}
	order := "rvbgyo"
	for c in order {
		count := letter_count[c]
		if count > 0 {
			distance += calc_dist(curr, c, letter_to_idx) + (count - 1) * 6
			curr = c
		}
	}
	fmt.println(distance)
}
