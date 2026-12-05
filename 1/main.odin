package main

import "core:os"
import "core:fmt"
import "core:strings"
import "core:strconv"
import "core:slice"

Pair :: struct {
	key, val: int,
}

main :: proc() {
	data, data_err := os.read_entire_file("./data.txt", context.allocator)
	defer delete(data)
	if data_err != os.ERROR_NONE {
		panic("oops")	
	}

	str := string(data)
	numbers := make(map[int]int)
	defer delete(numbers)

	for line in strings.split_lines_iterator(&str) {
		num := strconv.parse_int(line, 10) or_continue
		count := numbers[num] or_else 0
		numbers[num] = count + 1
	}

	pairs := make([]Pair, len(numbers))
	defer delete(pairs)

	i := 0
	for k, v in numbers {
		pairs[i] = Pair {k, v}
		i += 1
	}

	// part 1
	/*
	slice.sort_by(pairs, proc(i, j: Pair) -> bool {
		return i.val > j.val
	})
	*/

	// part 2
	slice.sort_by(pairs, proc(i, j: Pair) -> bool {
		return i.val < j.val
	})

	product := pairs[0].key * pairs[1].key * pairs[2].key
	fmt.println(product)
}
