{:ok, text} = File.read("input.txt")

defmodule Helpers do
  def biggest_leaving(chars, leaving) do
      {{biggest, _}, index} = chars
        |> Enum.slice(0..(length(chars) - (leaving + 1)))
        |> Enum.map(fn char -> Integer.parse(char) end)
        |> Enum.with_index()
        |> Enum.reduce({0, 0}, fn {num, idx}, {max, max_idx} ->
          if num > max do
            {num, idx}
          else
            {max, max_idx}
          end
        end)

        {biggest, Enum.slice(chars, (index + 1)..(length(chars)))}
  end
end

total =
  String.split(text, "\n")
  |> Enum.map(fn line ->
    chars = String.codepoints(line)
    {power , _ } = 11..0//-1 |>
      Enum.reduce({ 0, chars }, fn remaining, { sum, chars_left } ->
        { next_num, remaining } = Helpers.biggest_leaving(chars_left, remaining)
        { sum * 10 + next_num , remaining }
      end)

    power
  end)
  |> Enum.reduce(0, fn number, acc -> number + acc end)

IO.puts("Total is!")
IO.puts(total)
