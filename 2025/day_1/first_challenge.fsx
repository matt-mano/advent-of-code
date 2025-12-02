let lines = System.IO.File.ReadLines("./input.txt")
let multiplier (line : string)= if line.StartsWith "R" then 1 else -1
let rotationDistance(line : string) = line.Remove(0,1) |> int32
let rotate multiplier rotationDistance position = (multiplier * rotationDistance + 100000 + position) % 100
let mappedLines = lines |> Seq.map(fun line -> (multiplier line, rotationDistance line))
let (position, zeros) = Seq.fold (fun (position, zeroes) (multiplier, rotationDistance) -> (rotate multiplier rotationDistance position, if rotate multiplier rotationDistance position = 0 then zeroes + 1 else zeroes)) (50,0) mappedLines


printfn "%i" zeros