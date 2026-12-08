
defmodule Day7 do
  def eliminate(equations, variable) do
    pivot_entry =
      equations
      |> Enum.with_index()
      |> Enum.find(fn {{coeffs, _rhs}, _index} ->
        Map.get(coeffs, variable, 0) != 0
      end)

    case pivot_entry do
      nil ->
        equations

      {{pivot, pivot_rhs}, pivot_index} ->
        equations
        |> Enum.with_index()
        |> Enum.reduce([], fn {{coeffs, rhs}, index}, remaining ->
          cond do
            index == pivot_index ->
              remaining

            Map.get(coeffs, variable, 0) == 0 ->
              [{coeffs, rhs} | remaining]

            true ->
              factor = Map.fetch!(coeffs, variable) / Map.fetch!(pivot, variable)

              updated_coeffs =
                Enum.reduce(pivot, coeffs, fn {name, coefficient}, updated ->
                  value = Map.get(updated, name, 0) - factor * coefficient
                  Map.put(updated, name, value)
                end)
                |> Map.delete(variable)
                # Remove zero coefficients and small floating-point errors.
                |> Map.reject(fn {_name, coefficient} -> abs(coefficient) < 1.0e-10 end)

              updated_rhs =
                Enum.zip_with(rhs, pivot_rhs, fn value, pivot_value ->
                  value - factor * pivot_value
                end)

              [{updated_coeffs, updated_rhs} | remaining]
          end
        end)
        |> Enum.reverse()
    end
  end

  def part2 do
    lines =
    "input.txt"
    |> File.read!()
    |> String.split("\n", trim: true)

    all_keys =
    Enum.flat_map(lines, fn line ->
      [key | _] = String.split(line, " ")
      others = cond do
        String.contains?(line, "is between") ->
          [_, items] = String.split(line, " is between ")
          String.split(items, " and ")
        String.contains?(line, " is at ") ->
          []
        String.contains?(line, " from ") ->
          [String.split(line, " from ") |> Enum.at(1)]
      end
      [key | others]
    end)
    |> Enum.uniq()

    matrix =
    lines
    |> Enum.map(fn line ->
      [key | _] = String.split(line, " ")
      cond do
        String.contains?(line, "is at") ->
          [x, y] = Enum.at(String.split(line, " is at "), 1) |> String.split(",") |> Enum.map(&String.to_integer(&1))
          {%{key => 1}, [x, y]}
        String.contains?(line, " from ") ->
          [_,  afteris] = String.split(line, " is ")
          [coords, from_key] = String.split(afteris, " from ")
          [dx, dy] = coords |> String.split(",") |> Enum.map(&String.to_integer(&1))
          {%{key =>  1, from_key => -1}, [dx, dy]}
        String.contains?(line, " is between ") ->
          [key, others] = String.split(line, " is between ")
          [other1, other2] = String.split(others, " and ")
          {%{key =>  1, other1 =>-0.5, other2 =>-0.5}, [0, 0]}
      end
    end)

    remaining =
      all_keys
      |> Enum.filter(&not(&1 == "X"))
      |> Enum.sort()
      |> Enum.reduce(matrix, fn variable, equations ->
        eliminate(equations, variable)
      end)

      {%{"X" => coefficient}, rhs} = Enum.find(remaining, fn {coeffs, _rhs} -> Map.get(coeffs, "X", 0) != 0 end)
      Enum.map(rhs, &(&1 / coefficient))
  end
end

IO.puts("Part 2")
IO.inspect Day7.part2()
