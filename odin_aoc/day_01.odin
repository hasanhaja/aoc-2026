package main

import "core:os"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {
  lines, read_err := read_input("./day_01_input.txt")
  if read_err != nil {
    fmt.eprintln("Could not read input to strings")
    return
  }

  nums : [dynamic]int

  for line, i in lines {
    if i == len(lines) - 1 {
      continue
    }
    v, _ := strconv.parse_int(line)
    append(&nums, v)
  }

  part_1 := compute(nums[:], .Most)
  part_2 := compute(nums[:], .Least)

  fmt.printfln("Part 1: %d", part_1)
  fmt.printfln("Part 2: %d", part_2)
}

read_input :: proc(path: string, allocator := context.allocator) -> ([]string, os.Error) {
  data, read_err := os.read_entire_file(path, allocator)
  if read_err != os.ERROR_NONE {
    return nil, read_err
  }

  lines, split_err := strings.split(string(data), "\n")
  if split_err != nil {
    return nil, split_err
  }

  return lines, nil
}

compute :: proc(nums: []int, order: Order, allocator := context.allocator) -> int {
  results_map := make(map[int]int, allocator)
  defer delete(results_map)

  results : [dynamic][2]int

  frequencies(nums[:], &results_map)
  frequencies_as_sorted_tuple(&results_map, &results, order)

  return product_of_top_three(results[:])
}

product_of_top_three :: proc(results: [][2]int) -> int {
  assert(len(results) >= 3)
  a := results[0]
  b := results[1]
  c := results[2]

  assert(a[1] > 0)
  assert(b[1] > 0)
  assert(c[1] > 0)

  return a[0] * b[0] * c[0]
}

Order :: enum {Least, Most}

frequencies_as_sorted_tuple :: proc(results_map: ^map[int]int, results: ^[dynamic][2]int, order: Order) {
  for k, v in results_map {
    append(results, [2]int{k, v})
  }

  cmp :: proc(a, b: [2]int) -> slice.Ordering {
    return slice.cmp(a[1], b[1])
  }

  switch order {
    case .Most:
      slice.reverse_sort_by_cmp(results[:], cmp)
    case .Least:
      slice.sort_by_cmp(results[:], cmp)
  }
}

frequencies :: proc(nums: []int, results_map: ^map[int]int) {
  for n in nums {
    results_map[n] += 1
  }
}
