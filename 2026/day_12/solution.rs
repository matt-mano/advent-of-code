use std::collections::HashMap;
use std::fs;
use pathfinding::prelude::dijkstra_all;

#[derive(Debug)]
struct Room {
    recursive: Vec<Vec<u8>>,
    mundane: Vec<Vec<u8>>,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
struct Node {
    x: usize,
    y: usize,
    door: usize,
} // 0 left, 1 top, 2 right, 3 bottom

const STEP: [(isize, isize); 4] = [(-1, 0), (0, -1), (1, 0), (0, 1)];

fn successors(
    n: &Node,
    layout: &[Vec<u8>],
    child_table: &impl Fn(u8) -> CostTable,
) -> Vec<(Node, u64)> {
    let mut candidates = Vec::new();

    // Moves within the cell, look up the cost
    let table = child_table(layout[n.y][n.x]);
    for to in 0..4 {
        if let Some(cost) = table[n.door][to] {
            if to != n.door {
                candidates.push((Node { door: to, ..*n }, cost));
            }
        }
    }

    // Step through the door we're at, into the neighbour
    let (dx, dy) = STEP[n.door];
    let (nx, ny) = (n.x as isize + dx, n.y as isize + dy);
    let size = layout.len() as isize;
    if (0..size).contains(&nx) && (0..size).contains(&ny) {
        candidates.push((
            Node {
                x: nx as usize,
                y: ny as usize,
                door: (n.door + 2) % 4,
            },
            1,
        ));
    }

    candidates
}

type CostTable = [[Option<u64>; 4]; 4]; // cost[from_door][to_door]. If blocked -> None

fn solve(layout: &[Vec<u8>], child_table: impl Fn(u8) -> CostTable) -> CostTable {
    let doors = [
        Node { x: 0, y: 9, door: 0 },   // left
        Node { x: 9, y: 0, door: 1 },   // top
        Node { x: 18, y: 9, door: 2 },  // right
        Node { x: 9, y: 18, door: 3 },  // bottom
    ];
    let mut table: CostTable = [[None; 4]; 4];

    for (from, start) in doors.iter().enumerate() {
        let reached = dijkstra_all(start, |n| successors(n, layout, &child_table));
        for (to, goal) in doors.iter().enumerate() {
            table[from][to] = reached.get(goal).map(|&(_, cost)| cost);
        }
    }
    table
}

fn to_grid(text: &str) -> Vec<Vec<u8>> {
    text.lines().map(|line| line.as_bytes().to_vec()).collect()
}

fn main() {
    let contents =
        fs::read_to_string("./input.txt").expect("Should have been able to read the file");

    let room_descriptions = contents.trim().split("\n\n\n");

    let rooms: HashMap<u8, Room> = room_descriptions
        .map(|rd| {
            let parts: Vec<&str> = rd.split("\n\n").collect();
            let name = parts[0].as_bytes()[6];
            (
                name,
                Room {
                    recursive: to_grid(parts[1]),
                    mundane: to_grid(parts[2]),
                },
            )
        })
        .collect();

    const ALL_ZERO: CostTable = [[Some(0); 4]; 4];
    const BLOCKED: CostTable = [[None; 4]; 4];

    let mut tables: HashMap<u8, CostTable> = rooms
        .iter()
        .map(|(&name, room)| {
            (
                name,
                solve(
                    &room.mundane,
                    |c| if c == b'.' { ALL_ZERO } else { BLOCKED },
                ),
            )
        })
        .collect();

    for _ in 0..9 {
        let prev = tables;
        tables = rooms
            .iter()
            .map(|(&name, room)| (name, solve(&room.recursive, |c| prev[&c])))
            .collect();
    }

    println!("{:?}", tables[&b'T'][0][2]);
}
