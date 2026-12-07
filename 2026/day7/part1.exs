defmodule Day7 do
  def dfs(_, _, [], ordered), do: Enum.reverse(ordered)
  def dfs(graph, permanent, [{:finish, node} | rest], ordered) do
    if MapSet.member?(permanent, node) do #already finished
      dfs(graph, permanent, rest, ordered)
    else
      dfs(graph, MapSet.put(permanent, node), rest, [node | ordered])
    end
  end
  def dfs(graph, permanent, [node | rest], ordered) do
    if MapSet.member?(permanent, node) do
      dfs(graph, permanent, rest, ordered)
    else
      deps = elem(Map.get(graph, node), 0)
      dfs(graph, permanent, deps ++ [{:finish, node} | rest], ordered)
    end
  end

  def part1 do
    dependencies =
    "input.txt"
    |> File.read!()
    |> String.split("\n")
    |> Enum.map(fn line ->
      [key | rest] = String.split(line, " ")
      case String.split(line, " from ") do
        [_, dep] -> {key, {[dep], Enum.at(rest, 1) |> String.split(",") |> Enum.map(&String.to_integer(&1))}}
        _ -> case String.split(line, " is between ") do
          [_, deps] -> {key, {String.split(deps, " and "), "between"}}
          _ ->
            IO.inspect(rest)
            {key, {[], String.split(Enum.at(rest, 2), ",") |> Enum.map(&String.to_integer(&1))}}
        end
      end
    end)
    |> Map.new()
    IO.inspect(dependencies)
    ordering = dfs(dependencies, MapSet.new(), ["SHOVEL"], [])

    ordering
    |> Enum.reduce(dependencies, fn key, dependencies ->
      case Map.get(dependencies, key) do
        {[], [_, _]} -> dependencies
        {[dep], [dx, dy]} ->
          {_, [x, y]} = Map.get(dependencies, dep)
          Map.update(dependencies, key, {}, fn {orig_deps, _} -> {orig_deps, [x + dx, y + dy]} end)
        {[dep1, dep2], _} ->
          {_, [x1, y1]} = Map.get(dependencies, dep1)
          {_, [x2, y2]} = Map.get(dependencies, dep2)
          Map.update(dependencies, key, {}, fn {orig_deps, _} -> {orig_deps, [div(x1 + x2, 2), div(y1 + y2, 2)]} end)
      end
    end)
    |> Map.get("SHOVEL")
    |> elem(1)
  end
end

IO.puts("Part 1")
IO.inspect Day7.part1()
