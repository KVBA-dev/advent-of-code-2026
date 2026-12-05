package main

import "core:os"
import "core:fmt"
import "core:strings"
import "core:strconv"

ButtonType :: enum {
	Append,
	Mult,
	Div,
	Swap,
	Oct,
	Bksp,
}

Button :: struct {
	type: ButtonType,
	op1: int,
	op2: int,
}

push_value :: proc(old_val: int, button: Button) -> int {
	new_val: int
	switch button.type {
	case .Append:
		new_val = old_val * 10 + button.op1
	case .Mult:
		new_val = old_val * button.op1
	case .Div:
		new_val = old_val / button.op1
	case .Swap:
		acc := old_val
		sub := 0
		add := 0
		mult := 1
		for {
			if acc % 10 == button.op1 {
				sub += mult * button.op1
				add += mult * button.op2
			}
			mult *= 10
			acc /= 10
			if acc == 0 {
				break
			}
		}
		new_val = old_val - sub + add
	case .Oct:
		oct_str := fmt.tprintf("%o", old_val)
		new_val = strconv.parse_int(oct_str, 10) or_else panic("not a number somehow????????????")
	case .Bksp:
		new_val = old_val / 10
	case:
		panic("you should not be here")
	}
	if new_val < 10000 {
		return new_val
	}
	return old_val
}

main :: proc() {
	data := os.read_entire_file("./data.txt", context.allocator) or_else panic("oops")
	defer delete(data)

	str := string(data)

	fmt.println(push_value(070, Button {type = .Swap, op1 = 0, op2 = 6}))

	all_nums := make(map[int]struct{})
	defer delete(all_nums)

	buttons := make([dynamic]Button)
	defer delete(buttons)

	for tok in strings.split_iterator(&str, " ") {
		content := strings.trim(tok, "[]\n")
		if len(content) == 0 {
			continue
		}
		if content[len(content) - 1] == ']' {
			content = content[:len(content) - 1]
		}
		switch content[0] {
		case '*':
			val := strconv.parse_int(content[1:], 10) or_else panic("weird value at mult")
			append(&buttons, Button {type = .Mult, op1 = val})
		case '/':
			val := strconv.parse_int(content[1:], 10) or_else panic("weird value at div")
			append(&buttons, Button {type = .Div, op1 = val})
		case 'o':
			append(&buttons, Button {type = .Oct})
		case 'b':
			append(&buttons, Button {type = .Bksp})
		case:
			switch {
			case len(content) == 1:
				val := strconv.parse_int(content, 10) or_else panic("not a single digit")
				append(&buttons, Button {type = .Append, op1 = val})
			case content[1] == '-':
				val1 := strconv.parse_int(content[:1], 10) or_else panic("???")
				val2 := strconv.parse_int(content[3:], 10) or_else panic("?????????")
				append(&buttons, Button {type = .Swap, op1 = val1, op2 = val2})
			case:
				val := strconv.parse_int(content, 10) or_else panic("?!??!?!?!?!???!?")
				append(&buttons, Button {type = .Append, op1 = val})
			}
		}
	}

	for b in buttons {
		fmt.println(b)
	}

	num := 0

	traverse :: proc(buttons: []Button, all_nums: ^map[int]struct{}, init_value: int, depth: int) {
		num_of_nums := len(all_nums)
		for b in buttons {
			num := push_value(init_value, b)
			all_nums[num] = {}
			if len(all_nums) > num_of_nums {
				num_of_nums = len(all_nums)
				if depth == -1 {
					traverse(buttons, all_nums, num, -1)
				}
				if depth > 1 {
					traverse(buttons, all_nums, num, depth - 1)
				}
			}
		}
	}

	// part 1
	// traverse(buttons[:], &all_nums, 0, 3)

	// part 2
	traverse(buttons[:], &all_nums, 0, -1)



	num = 0
	for n in all_nums {
		if n < 10000 {
			num += n
		}
	}
	fmt.println(num)

}
