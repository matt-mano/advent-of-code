//> using scala 3.10.1

@main
def solution(): Unit = {
  val lines = scala.io.Source.fromFile("input.txt").getLines()
  val instructionCount = lines.foldRight(0)((next: String, acc: Int) => {
    minMask(next) + acc
  })
  println(instructionCount)

  val wholeThing = scala.io.Source.fromFile("input.txt").getLines().mkString("")
  println(minMask(wholeThing))
}

def minMask(pattern: String): Int = {
  var slices = 1
  while(slices < pattern.length) {
    if (slice(pattern, slices).forall(slice => closeEnough(slice))) {
      return slices
    }

    slices = slices + 1
  }

  pattern.length
}

def slice(pattern: String, slices: Int): List[String] =
  List.tabulate(slices)(slice => (slice until pattern.length by slices).map(positon => pattern(positon)).mkString)

def closeEnough(letters: String): Boolean = 
    letters.filter(letter => letter != '?').distinct.length <= 1