let lines = System.IO.File.ReadLines("./input.txt")
let multiplier (line : string)= if line.StartsWith "R" then 1 else -1
let rotationDistance(line : string) = line.Remove(0,1) |> int32
let rotate multiplier rotationDistance position = 
    let hundreds = rotationDistance / 100
    let rotationDistanceTens = rotationDistance % 100
    let newPos = position + (multiplier * rotationDistanceTens)
    let passedInReverse = if newPos <= 0 && position <> 0 then 1 else 0
    let passedForward = if newPos >= 100 then 1 else 0
    ((newPos + 100000) % 100, hundreds + passedForward + passedInReverse)
    
let mappedLines = lines |> Seq.map(fun line -> (multiplier line, rotationDistance line))
let (position, zeros) = Seq.fold (fun (position, zeroes) (multiplier, rotationDistance) -> 
    let (newPos, zeroesToAdd) = rotate multiplier rotationDistance position
    // printfn "Moving to %i, passed zero %i times moving %i in the %i direction" newPos zeroesToAdd rotationDistance multiplier
    (newPos, zeroes + zeroesToAdd) ) (50,0) mappedLines


printfn "%i" zeros