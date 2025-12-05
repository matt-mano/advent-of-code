import java.io.File

fun main() {
    val text = File("input.txt").readText()
    val grid = text.split("\n").toTypedArray()
        .map { it.map { it == '@'}.toMutableList() }

    var count = 0
    var found = true

    // There's definitley a better way to do this...
    while(found) {
        found = false
        for (i in 0 until grid.count()) {
            for (j in 0 until grid[0].count()){
                val row = grid[i]
                val spot = row[j]

                if (spot) {
                    val around = countAround(i,j,grid)
                    if (around < 4) {
                        count = count + 1
                        row[j] = false
                        found = true
                    }
                }
            }
        }
    }

    println("Count: ")
    println(count)
}

fun countAround(x: Int, y: Int, grid: List<List<Boolean>>): Int {
    val pairsToCheck: MutableList<List<Int>> = mutableListOf()
    pairsToCheck.add(listOf(x-1, y-1))
    pairsToCheck.add(listOf(x-1, y))
    pairsToCheck.add(listOf(x-1, y + 1))
    pairsToCheck.add(listOf(x, y - 1))
    pairsToCheck.add(listOf(x, y + 1))
    pairsToCheck.add(listOf(x+1, y-1))
    pairsToCheck.add(listOf(x+1, y))
    pairsToCheck.add(listOf(x+1, y+1))

    return pairsToCheck.filter { it[0] >= 0 && it[1] >= 0 && it[0] < grid.count() && it[1] < grid[0].count() }
        .fold(0) { acc, point ->
            val row = grid[point[0]]
            val spot = row[point[1]]

            if (spot) {
                acc + 1
            } else {
                acc
            }
        }


}