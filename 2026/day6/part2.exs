defmodule Day6 do
  def bfs(_, _, [], [], _, _), do: nil
  def bfs(visited, graph, [], neighbours, layer, target) do
    bfs(visited, graph, neighbours, [], layer + 1, target)
  end
  def bfs(visited, graph, [u | tail], neighbours, layer, target) do
    cond do
      u == target -> layer
      MapSet.member?(visited, u) -> bfs(visited, graph, tail, neighbours, layer, target)
      true -> visited
      |> MapSet.put(u)
      |> bfs(graph, tail, MapSet.to_list(graph[u]) ++ neighbours, layer, target)
    end
  end

  def part2 do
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

    [distances1, distances2] =
    ["431", "1491"]
    |> Enum.map(fn corner ->
      ["1", "2", "3", "2026"]
      |> Enum.map(fn dest -> bfs(MapSet.new(), graph, [corner], [], 0, dest)  end)
    end)

    #This isn't the real answer, this was numbers informing a system of equations to solve the answer, which I haven't put into this code yet

  end
end

IO.puts("Part 2")
IO.inspect Day6.part2()
