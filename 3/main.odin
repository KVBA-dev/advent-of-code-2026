package main

import "core:os"
import "core:fmt"
import "core:strings"

main :: proc() {
	data := os.read_entire_file("./data.txt", context.allocator) or_else panic("oops")
	defer delete(data)

	str := string(data)

	tree_positions := make(map[[2]int]struct{})
	defer delete(tree_positions)

	len_x := 0
	y := 0
	for line in strings.split_lines_iterator(&str) {
		len_x = len(line)
		for c, x in line {
			if c == '#' {
				tree_positions[[2]int{x, y}] = {}
			}
		}
		y += 1
	}
	len_y := y

	fmt.println("len_x =", len_x, "len_y =", len_y)

	squares := 0
	for p in tree_positions {
		// p is top-left point

		// part 1
		// offset := 0

		// part 2
		offset := -len_y + 1
		checking: for {
			i := 1

			for {
				top_right := p + {i, offset}
				bottom_left := p + {-offset, i}
				bottom_right := p + {i - offset, i + offset}
				if p.x + i - offset >= len_x || p.y + i + offset >= len_y {
					// out of bounds
					break
				}
				if top_right in tree_positions &&
					bottom_left in tree_positions &&
					bottom_right in tree_positions {
						squares += 1
					}
				i += 1
			}
			offset += 1
			if offset > 0 {
				break checking
			}
		}
	}
	fmt.println(squares)
}
