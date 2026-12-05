package main

import "core:os"
import "core:fmt"
import "core:strings"

LetterPosition :: struct {
	letter: rune,
	pos: int,
}

main :: proc() {
	data := os.read_entire_file("./data.txt", context.allocator) or_else panic("oops")
	defer delete(data)

	str := string(data)

	// part 2
	builder: strings.Builder
	strings.builder_init(&builder)
	defer strings.builder_destroy(&builder)
	for line in strings.split_lines_iterator(&str) {
		fmt.sbprint(&builder, line)
	}
	str = strings.to_string(builder)

	unique_letters := make(map[rune]struct{})
	letter_positions := make([dynamic]LetterPosition)
	positions_mod := make(map[LetterPosition]struct{})
	unique_mod := make(map[int]struct{})
	defer {
		delete(letter_positions)
		delete(unique_letters)
		delete(positions_mod)
		delete(unique_mod)
	}
	all_lengths := 0
	for line in strings.split_lines_iterator(&str) {
		clear(&letter_positions)
		clear(&unique_letters)
		clear(&positions_mod)
		clear(&unique_mod)


		for c, i in line {
			if c != '?' {
				unique_letters[c] = {}
				append(&letter_positions, LetterPosition{c, i})
			}
		}

		if len(letter_positions) == 0 {
			all_lengths += 1
			continue
		}

		min_mod := len(unique_letters)
		outer: for {
			clear(&positions_mod)
			clear(&unique_mod)
			if min_mod > len(line) {
				fmt.printfln("error: reached mod %v in line %v of length %v", min_mod, line, len(line))
				panic("owie")
			}
			for lp in letter_positions[:] {
				positions_mod[{lp.letter, lp.pos % min_mod}] = {}
			}
			for pm in positions_mod {
				unique_mod[pm.pos] = {}
			}
			if len(positions_mod) != len(unique_mod) {
				min_mod += 1
				continue outer
			}
			break
		}
		all_lengths += min_mod
	}
	fmt.println(all_lengths)
}
