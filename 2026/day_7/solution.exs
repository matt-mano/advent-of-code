defmodule Helpers do
  @between_pattern ~r/([A-Z]*) is between ([A-Z]*) and ([A-Z]*)/
  @at_pattern ~r/([A-Z]*) is at ([0-9]*),([0-9]*)/
  @from_pattern ~r/([A-Z]*) is ([+-][0-9]*),([+-][0-9]*) from ([A-Z]*)/

  def parse_line(line) do
    cond do
      Regex.match?(@between_pattern, line) -> parse_between(line)
      Regex.match?(@at_pattern, line) -> parse_at(line)
      Regex.match?(@from_pattern, line) -> parse_from(line)
    end
  end

  def parse_between(line) do
    data = Enum.at(Regex.scan(@between_pattern, line),0)
    %{
      node: Enum.at(data,1),
      type: "between",
      first: Enum.at(data, 2),
      second: Enum.at(data,3),
    }
  end

  def parse_at(line) do
    data = Enum.at(Regex.scan(@at_pattern, line),0)
    %{
      node: Enum.at(data,1),
      type: "at",
      x_val: Enum.at(data,2),
      y_val: Enum.at(data,3),
    }
  end

  def parse_from(line) do
    data = Enum.at(Regex.scan(@from_pattern, line),0)
    %{
      node: Enum.at(data,1),
      type: "from",
      x_offset: Enum.at(data,2),
      y_offset: Enum.at(data,3),
      from: Enum.at(data,4),
    }
  end

  def evaluate_line(line, instructions) do
    IO.inspect(line)
    case line do
      %{ type: "between" } -> average(evaluate_line(instructions[line.first], instructions), evaluate_line(instructions[line.second], instructions))
      %{ type: "at" } -> { String.to_integer(line.x_val), String.to_integer(line.y_val) }
      %{ type: "from" } -> offset(evaluate_line(instructions[line.from], instructions), line.x_offset, line.y_offset)
    end
  end

  def offset({x, y}, x_offset, y_offset) do
    { x + String.to_integer(x_offset), y + String.to_integer(y_offset) }

  end

  def average({x1, y1}, {x2, y2}) do
    { div(x1 + x2, 2), div(y1 + y2, 2) }
  end

end

defmodule Gauss do
  @between_pattern ~r/([A-Z]*) is between ([A-Z]*) and ([A-Z]*)/
  @at_pattern ~r/([A-Z]*) is at ([0-9]*),([0-9]*)/
  @from_pattern ~r/([A-Z]*) is ([+-][0-9]*),([+-][0-9]*) from ([A-Z]*)/

  def parse_line(line) do
    cond do
      Regex.match?(@between_pattern, line) -> parse_between(line)
      Regex.match?(@at_pattern, line) -> parse_at(line)
      Regex.match?(@from_pattern, line) -> parse_from(line)
    end
  end

  def parse_between(line) do
    data = Enum.at(Regex.scan(@between_pattern, line),0)
    {%{
      Enum.at(data,1) => 2,
      Enum.at(data, 2) => -1,
      Enum.at(data,3) => -1,
    }, {0,0}}
  end


  def parse_at(line) do
    data = Enum.at(Regex.scan(@at_pattern, line),0)
    {%{
      Enum.at(data,1) => 1,
    }, { String.to_integer(Enum.at(data,2)), String.to_integer(Enum.at(data,3))}
    }
  end

  def parse_from(line) do
    data = Enum.at(Regex.scan(@from_pattern, line),0)
    {%{
      Enum.at(data,1) => 1,
      Enum.at(data,4) => -1
    }, { String.to_integer(Enum.at(data,2)), String.to_integer(Enum.at(data,3))
    }}
  end

  def reduce(instructions, pivots) do
    [pivot_row | rest] = instructions
    { coeffs, constants } = pivot_row
    [{ pivot, pivot_coeff } | _] = Map.to_list(coeffs)

    new_ins = Enum.map(rest, fn {coeffs, _} = line ->
      if Map.has_key?(coeffs, pivot), do: reduce_line(pivot_row, pivot, line), else: line
    end)
    |> Enum.filter(fn {c, _} -> c != %{} end)

    new_pivots = Enum.map(pivots, fn { pv, {coeffs, _} = row } = line ->
      if Map.has_key?(coeffs, pivot), do: { pv, reduce_line(pivot_row, pivot, row)}, else: line
    end)
    |> Map.new(fn {piv, data} -> {piv, data} end)

    real_new_pivots = Map.put(new_pivots, pivot, pivot_row)
    if new_ins == [], do: find_x(real_new_pivots["X"]), else: reduce(new_ins, real_new_pivots)

  end

  def reduce_line({p_coeffs, p_consts} = pivot, pivot_variable, {coeffs, _} = line) do
    left_scale = coeffs[pivot_variable] * -1
    right_scale = p_coeffs[pivot_variable]

    { p_coeffs, p_consts } = scale_all(pivot, left_scale)
    { coeffs, consts } = scale_all(line, right_scale)

    coeffs = Map.merge(p_coeffs, coeffs, fn _, p, l -> p + l end) |> Map.reject(fn {_, v} -> v == 0 end)
    consts = add_2_tuples(p_consts, consts)

    {coeffs, consts}
  end

  def find_x({ coeffs, {x, y}}) do
    divisor = coeffs["X"]
    { x / divisor, y / divisor}
  end

  def scale_all({coeffs, consts}, scale) do
    new_coeffs = Enum.map(coeffs, fn {k,v} -> { k, scale * v} end) |> Map.new(fn {k, v} -> {k, v} end)
    new_consts = scale_2_tuple(consts, scale)

    {new_coeffs, new_consts}
  end

  def add_2_tuples({a, b}, {c, d}) do
    {a + c, b + d}
  end

  def scale_2_tuple({a, b}, c) do
    {a * c, b * c}
  end
end

# Part 1: Just recursively evaluate
{:ok, text} = File.read("input.txt")
instructions = (
  String.split(text, "\n")
  |> Enum.map(fn line -> Helpers.parse_line(line) end)
  |> Map.new(&{&1.node, &1})

)

Helpers.evaluate_line(instructions["SHOVEL"], instructions)


matrix = (
  String.split(text, "\n")
  |> Enum.map(fn line -> Gauss.parse_line(line) end)
)


Gauss.reduce(matrix, %{})
