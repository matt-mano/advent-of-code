import 'dart:io';

main() async {
  final contents = await File('input.txt').readAsLines();

  final width = contents[0].length;
  final height = contents.length;

  var squares = 0;
  var rhombuses = 0;

  // I totally mangled my X and Y here, assume this is a YX axis
  // because I'm not redoing it
  for (var spotY = 0; spotY < width; spotY++) {
    for (var spotX = 0; spotX < height; spotX++) {
      // Part 1 Test
      var size = 1;
      while (spotX + size < width && spotY + size < height) {
        if (contents[spotX][spotY] == '#' &&
            contents[spotX][spotY + size] == '#' &&
            contents[spotX + size][spotY] == '#' &&
            contents[spotX + size][spotY + size] == '#') {
          squares++;
          rhombuses++;
        }

        var spin = 1;
        while (spin < size) {
          if (contents[spotX + spin][spotY] == '#' && 
              contents[spotX + size][spotY + spin] == '#' &&
              contents[spotX][spotY + size - spin] == '#' &&
              contents[spotX + size - spin][spotY + size] == '#') {
            rhombuses++;
          }
          spin++;
        }

        size++;
      }
    }
  }

  print(
    "There are " +
        squares.toString() +
        " squares, and " +
        rhombuses.toString() +
        " rhombuses.",
  );
}
