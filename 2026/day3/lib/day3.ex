defmodule Day3 do
  @moduledoc """
  Documentation for `Day3`.
  """

  @doc """
  Hello world.

  ## Examples

      iex> Day3.hello()
      :world

  """
  def part1 do
    grid = File.read!("input.txt") |> String.split() |> Enum.map(&String.graphemes/1)
    coords = grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
        row
        |> Enum.with_index()
        |> Enum.filter(fn {val, _x} -> val == "#" end)
        |> Enum.map(fn {_val, x} -> {x, y} end)
    end)
    coord_set = MapSet.new(coords)
    by_row = Enum.group_by(coords, fn{_x, y} -> y end)
    by_col = Enum.group_by(coords, fn{x, _y} -> x end)

    IO.inspect Enum.reduce(coords, 0, fn {x, y}, acc ->
        row_matches = Map.get(by_row, y, [])
        |> Enum.filter((&elem(&1, 0) > x))
        col_matches = Map.get(by_col, x, [])
        |> Enum.filter((&elem(&1, 1) > y))

        others =
            Enum.flat_map(row_matches, fn {cx, _} ->
                col_matches
                |> Enum.filter(fn {_, cy} -> cy - y == cx - x end)
                |> Enum.map(fn {_, cy} -> {cx, cy} end)
            end)
            |> Enum.filter(fn c ->
                MapSet.member?(coord_set, c)
            end)
            |> Enum.count()
        acc + others
    end)
  end

  def part2 do
    grid = File.read!("input.txt") |> String.split() |> Enum.map(&String.graphemes/1)
    coords = grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
        row
        |> Enum.with_index()
        |> Enum.filter(fn {val, _x} -> val == "#" end)
        |> Enum.map(fn {_val, x} -> {x, y} end)
    end)
    coord_set = MapSet.new(coords)

    IO.puts Enum.reduce(coords, {coords, 0}, fn {x1, y1}, {[_ | rest], acc} ->
        matches = Enum.count(rest, fn {x2, y2} ->
            {dx, dy} = {x2 - x1, y2 - y1}
            dx > 0 && dy >= 0 && MapSet.member?(coord_set, {x1 - dy, y1 + dx}) && MapSet.member?(coord_set, {x2 - dy, y2 + dx})
        end)
        {rest, acc + matches}
    end)
    |> elem(1)

  end
end
