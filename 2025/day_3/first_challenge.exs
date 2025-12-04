{:ok, text} = File.read("input.txt")

total =
  String.split(text, "\n")
  |> Enum.map(fn line ->
    chars = String.codepoints(line)

    {{first_num, _}, idx} =
      chars
      |> Enum.slice(0..(length(chars) - 2))
      |> Enum.map(fn char -> Integer.parse(char) end)
      |> Enum.with_index()
      |> Enum.reduce({0, 0}, fn {num, idx}, {max, max_idx} ->
        if num > max do
          {num, idx}
        else
          {max, max_idx}
        end
      end)

    {{second_num, _}, _} =
      chars
      |> Enum.slice((idx + 1)..(length(chars) - 1))
      |> Enum.map(fn char -> Integer.parse(char) end)
      |> Enum.with_index()
      |> Enum.reduce({0, 0}, fn {num, idx}, {max, max_idx} ->
        if num > max do
          {num, idx}
        else
          {max, max_idx}
        end
      end)

    first_num * 10 + second_num
  end)
  |> Enum.reduce(0, fn number, acc -> number + acc end)

IO.puts("Total is!")
IO.puts(total)
