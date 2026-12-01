let numbers = 
    System.IO.File.ReadLines("./input.txt") 
    |> Seq.map(int32)
let frequncies = 
    numbers 
    |> Seq.groupBy(fun n -> n) 
    |> Seq.map(fun (number, listOf) -> (number, Seq.length(listOf)))

let productOfImportantStuff = 
    frequncies  
    |> Seq.sortByDescending(fun (_,count) -> count) 
    |> Seq.take(3) |> Seq.map(fun (num, _) -> num) 
    |> Seq.fold(fun acc num -> acc * num) 1
let productOfUnimportantStuff = 
    frequncies  
    |> Seq.sortBy(fun (_,count) -> count) |> Seq.take(3) 
    |> Seq.map(fun (num, _) -> num) 
    |> Seq.fold(fun acc num -> acc * num) 1


printfn "Important stuff: %i, Not important stuff: %i" productOfImportantStuff productOfUnimportantStuff