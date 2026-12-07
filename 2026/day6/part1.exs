defmodule Day6 do
  defp is_edge(graph, n) do
    Map.get(graph, n)
    |> MapSet.size() <= 3
  end

  defp bfs(_, _, [], [], _), do: nil
  defp bfs(visited, graph, [], neighbours, layer) do
    bfs(visited, graph, neighbours, [], layer + 1)
  end
  defp bfs(visited, graph, [u | tail], neighbours, layer) do
    cond do
      is_edge(graph, u) -> layer
      MapSet.member?(visited, u) -> bfs(visited, graph, tail, neighbours, layer)
      true -> visited
      |> MapSet.put(u)
      |> bfs(graph, tail, MapSet.to_list(graph[u]) ++ neighbours, layer)
    end
  end

  def part1 do
    graph = "input.txt"
    |> File.read!()
    |> String.split()
    |> Enum.reduce(%{}, fn line, acc ->
      [num, connections] = String.split(line, "-")
      conn_set = String.split(connections, ",")
      |> MapSet.new()
      acc = Map.update(acc, num, conn_set, fn set -> MapSet.union(set, conn_set) end)
      # bidirectional
      Enum.reduce(conn_set, acc, fn conn, acc ->
        Map.update(acc, conn, MapSet.new([num]), fn list -> MapSet.union(list, MapSet.new([num])) end)
      end)
    end)

    Enum.reduce(graph, {-1, -1}, fn {num, conns}, {highest, max_depth} ->
      depth = bfs(MapSet.new(), graph, [num], [], 0)
      cond do
        depth > max_depth -> {num, depth}
        true -> {highest, max_depth}
      end
    end)
  end
end

IO.puts("Part 1")
IO.inspect Day6.part1()
