package main

import (
	"fmt"
	"maps"
	"os"
	"slices"
	"strconv"
	"strings"
)

type Node struct {
	Value       int
	Connections map[int]*Node
	Poisoned    bool
	TaxiFrom    map[int]int
}

func BuildNode(value int, connections []int, existing map[int]*Node) *Node {
	node, hasNode := existing[value]
	if !hasNode {
		node = new(Node)
		node.Value = value
		node.Connections = map[int]*Node{}
		node.TaxiFrom = map[int]int{}
		existing[node.Value] = node
	}

	for _, connectionValue := range connections {
		connection, hasConnection := existing[connectionValue]
		if hasConnection {
			node.Connections[connectionValue] = connection
			connection.Connections[value] = node
		} else {
			connection = new(Node)
			connection.Value = connectionValue
			connection.Connections = map[int]*Node{}
			connection.TaxiFrom = map[int]int{}
			node.Connections[connectionValue] = connection
			connection.Connections[value] = node
			existing[connectionValue] = connection
		}
	}

	return node
}

func GetTaxiRates(startingPoint int, distance int, nodes []*Node, existing map[int]*Node) {

	nextRound := map[int]*Node{}

	for _, node := range nodes {
		if node.TaxiFrom[startingPoint] == 0 && node.Value != startingPoint {
			node.TaxiFrom[startingPoint] = distance
		}

		for conn := range node.Connections {
			if existing[conn].Value != startingPoint && existing[conn].TaxiFrom[startingPoint] == 0 {
				nextRound[conn] = existing[conn]
			}
		}
	}

	if len(nextRound) > 0 {
		GetTaxiRates(startingPoint, distance+1, slices.Collect(maps.Values(nextRound)), existing)
	}
}

func abs(input int) int {
	if input < 0 {
		return input * -1
	} else {
		return input
	}
}

func main() {
	text, _ := os.ReadFile("input.txt")
	instructions := strings.Split(string(text), "\n")
	existing := map[int]*Node{}

	for _, instruction := range instructions {
		numStrings := strings.Split(instruction, "-")
		value, _ := strconv.Atoi(numStrings[0])
		numStrings = strings.Split(numStrings[1], ",")
		numNums := make([]int, len(numStrings))
		for i, s := range numStrings {
			numNums[i], _ = strconv.Atoi(s)
		}

		BuildNode(value, numNums, existing)
	}

	// Part 1: Walk from the edges in to find the center
	left := len(existing)
	for _, node := range existing {
		if len(node.Connections) < 3 {
			node.Poisoned = true
			left -= 1
		}
	}

	for left > 1 {
		toPoison := []*Node{}
		for _, node := range existing {
			if node.Poisoned {
				for _, conn := range node.Connections {
					if !conn.Poisoned {
						toPoison = append(toPoison, conn)
					}
				}
			}
		}

		for _, node := range toPoison {
			if !node.Poisoned {
				node.Poisoned = true
				left -= 1
			}
		}
	}

	for _, node := range existing {
		if !node.Poisoned {
			fmt.Println("Remaining middle node: ", node.Value)
		}
	}

	// Part 2, we'll find how far each point is from each of our anchors
	GetTaxiRates(1, 0, []*Node{existing[1]}, existing)
	GetTaxiRates(2, 0, []*Node{existing[2]}, existing)
	GetTaxiRates(3, 0, []*Node{existing[3]}, existing)
	GetTaxiRates(2026, 0, []*Node{existing[2026]}, existing)

	oneX := 47
	oneY := 30
	twoX := 29
	twoY := 59
	threeX := 56
	threeY := 35
	fourthX := -1
	fourthY := -1
	taxiOne := existing[1].TaxiFrom[2026]
	taxiTwo := existing[2].TaxiFrom[2026]
	taxiThree := existing[3].TaxiFrom[2026]

	for valueFourth := range existing {
		// Need a 4th+ point, 3 isn't enough to triangulate fully
		// Can't be 1,2, or 3
		// But some of the points can be triangulated, just have to find one
		if valueFourth < 4 {
			continue
		}

		taxiOneFourth := existing[valueFourth].TaxiFrom[1]
		taxiTwoFourth := existing[valueFourth].TaxiFrom[2]
		taxiThreeFourth := existing[valueFourth].TaxiFrom[3]

		candidates := []string{}

		//There are efficient ways to solve this
		// this is not one of them
		for xfourth := 30; xfourth < 90; xfourth++ {
			for yfourth := 30; yfourth < 90; yfourth++ {
				if (abs(xfourth-oneX)+abs(yfourth-oneY) == taxiOneFourth) &&
					(abs(xfourth-twoX)+abs(yfourth-twoY) == taxiTwoFourth) &&
					(abs(xfourth-threeX)+abs(yfourth-threeY) == taxiThreeFourth) {
					candidates = append(candidates, fmt.Sprintf("%d-%d", xfourth, yfourth))
					fourthX = xfourth
					fourthY = yfourth
				}
			}

		}

		if len(candidates) == 1 {
			fmt.Println("Trying ", valueFourth)
			taxiFourth := existing[valueFourth].TaxiFrom[2026]
			winningCandidates := []string{}

			//Do it again for 2026
			for x := 30; x < 90; x++ {
				for y := 30; y < 90; y++ {
					if (abs(x-oneX)+abs(y-oneY) == taxiOne) &&
						(abs(x-twoX)+abs(y-twoY) == taxiTwo) &&
						(abs(x-threeX)+abs(y-threeY) == taxiThree) &&
						(abs(x-fourthX)+abs(y-fourthY) == taxiFourth) {
						winningCandidates = append(winningCandidates, fmt.Sprintf("%d-%d", x, y))
					}
				}
			}

			// Sometimes the fourth point isn't enough to triangulate, we'll need to try a different one
			if len(winningCandidates) == 1 {
				fmt.Print("Found 2026! ")
				fmt.Println(winningCandidates[0])
				break
			} else {
				fmt.Println("Found a bunch of candidates:", len(winningCandidates))
			}
		}
	}
}
