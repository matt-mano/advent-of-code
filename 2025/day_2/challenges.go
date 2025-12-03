package main

import (
	"fmt"
	"os"
	"slices"
	"strconv"
	"strings"
)

func main() {
	text, _ := os.ReadFile("input.txt")
	ranges := strings.Split(string(text), ",")
	first_total := 0
	second_total := 0

	for _, textRange := range ranges {
		bounds := strings.Split(textRange, "-")
		lower, _ := strconv.Atoi(bounds[0])
		upper, _ := strconv.Atoi(bounds[1])

		i := lower
		for i <= upper {
			if isDoubleRepeat(i) {
				first_total += i
			}
			if isMultipleRepeat(i) {
				second_total += i
			}

			i++
		}
	}
	fmt.Print("Part one total!: ")
	fmt.Println(first_total)
	fmt.Print("Part two total!: ")
	fmt.Println(second_total)
}

func isDoubleRepeat(number int) bool {
	text := []rune(strconv.Itoa(number))
	if len(text)%2 != 0 {
		return false
	}

	halfway := len(text) / 2
	for i := 0; i < halfway; i++ {
		if text[i] != text[halfway+i] {
			return false
		}
	}

	return true
}

func isMultipleRepeat(number int) bool {
	text := []rune(strconv.Itoa(number))
	max_repeat := len(text)
	found := false

	for repeatCount := 2; repeatCount <= max_repeat; repeatCount++ {
		if found {
			break
		}

		if (len(text) % repeatCount) != 0 {
			continue
		}
		charsIn := len(text) / repeatCount
		firstSlice := text[0:charsIn]
		found = true
		for sliceSection := 1; sliceSection < repeatCount; sliceSection++ {
			nextSlice := text[sliceSection*charsIn : (sliceSection+1)*charsIn]
			if !(slices.Equal(firstSlice, nextSlice)) {
				found = false
				break
			}
		}
	}

	return found
}
