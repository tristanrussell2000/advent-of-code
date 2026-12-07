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

  def orient({y, x}, swap, sy, sx) do
    {y, x} = if swap, do: {x, y}, else: {y, x}
    {sy * y, sx * x}
  end

  def find_corners(graph) do
    graph
    |> Enum.filter(fn {_, neighbours} ->
      MapSet.size(neighbours) == 2
    end)
    |> Enum.map(fn {id, _} -> id end)
  end

  def adjacent_corners(graph) do
    [a | others] = find_corners(graph)

    {b, w} = others
    |> Enum.map(fn corner ->
      # map corner to distance from first corner
      {corner, bfs(MapSet.new(), graph, [a], [], 0, corner)}
    end)
    |> Enum.min_by(fn {_, distance} -> distance end) # find minimum distance( should be two, finds first one, is adjacent to first corner)

    {a, b, w}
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

    # disclaimer, much of the code written after this point (including non bfs functions called)
    # was written with a little LLM help, but only after getting the correct answer already
    # this code represents what I essentially did by hand / in a repl / with wolfram alpha
    # I find the corners, find two adjacent corners, calculated the distance to each point
    # from each of the two corners. Then listed out the relative coordinates to the real ones, and
    # figured out the transforms. But this represents an algorithm to actually do this in code and not rely on intuition

    {corner_a, corner_b, w} = adjacent_corners(graph)

    [distances1, distances2] =
    [corner_a, corner_b]
    |> Enum.map(fn corner ->
      ["1", "2", "3", "2026"]
      |> Enum.map(fn dest -> bfs(MapSet.new(), graph, [corner], [], 0, dest)  end)
    end)

    known = [{47, 30}, {29, 59}, {56, 35}]

    relative = Enum.zip(distances1, distances2)
    |> Enum.map(fn {da, db} ->
      {div(da + db - w, 2), div(da - db + w, 2)}
    end)

    orientations = for swap <- [false, true],
                       sy <- [1, -1],
                       sx <- [1, -1] do
      Enum.map(relative, fn coord ->
        orient(coord, swap, sy, sx)
      end)
    end

    Enum.find_value(orientations, fn coords ->
      [{y, x} | _] = coords
      [{ky, kx} | _] = known

      dy = ky - y
      dx = kx - x

      translated = Enum.map(coords, fn {y, x} ->
        {y + dy, x + dx}
      end)

      if Enum.take(translated, 3) == known do
        List.last(translated)
      end
    end)
  end
end

IO.puts("Part 2")
IO.inspect Day6.part2()
