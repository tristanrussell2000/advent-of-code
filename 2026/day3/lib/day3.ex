defmodule Day3 do
  @moduledoc """
  Documentation for `Day3`.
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

  defp parse_grid() do
    grid = File.read!("input.txt") |> String.split() |> Enum.map(&String.graphemes/1)
    coords = grid
    |> Enum.with_index()
    |> Enum.flat_map(fn {row, y} ->
        row
        |> Enum.with_index()
        |> Enum.filter(fn {val, _x} -> val == "#" end)
        |> Enum.map(fn {_val, x} -> {x, y} end)
    end)
    coords
  end

  def part2_sync(coords) do
    coord_set = MapSet.new(coords)
    Enum.reduce(coords, {coords, 0}, fn {x1, y1}, {[_ | rest], acc} ->
        matches = Enum.count(rest, fn {x2, y2} ->
            {dx, dy} = {x2 - x1, y2 - y1}
            dx > 0 && dy >= 0 && MapSet.member?(coord_set, {x1 - dy, y1 + dx}) && MapSet.member?(coord_set, {x2 - dy, y2 + dx})
        end)
        {rest, acc + matches}
    end)
    |> elem(1)

  end

  def part2_parallel(coords, batch \\ 50) do
    table = :ets.new(:coords, [:set, :protected, read_concurrency: true])
    :ets.insert(table, Enum.map(coords, fn pos -> {pos} end))

    try do
        Stream.unfold(coords, fn
            [] -> nil
            [p1 | rest] -> {{p1, rest}, rest}
        end)
        |> Stream.chunk_every(batch)
        |> Task.async_stream(
            fn batch ->
                Enum.reduce(batch, 0, fn {{x1, y1}, rest}, batch_acc ->
                    matches = Enum.count(rest, fn{x2, y2} ->
                        {dx, dy} = {x2 - x1, y2 - y1}
                        dx > 0 && dy >= 0 && :ets.member(table, {x1 - dy, y1 + dx}) && :ets.member(table, {x2 - dy, y2 + dx}) end)
                    batch_acc + matches
                end)
            end,
            ordered: false
        )
        |> Enum.reduce(0, fn {:ok, count}, acc -> acc + count end)
    after
        :ets.delete(table)
    end
  end

  # Benchmark code I had an llm write
  def part2_timed do
    coords = parse_grid()
    IO.puts("Total '#' points: #{length(coords)}")
    IO.puts("CPU cores available: #{System.schedulers_online()}\n")

    # Warmup
    _ = part2_sync(coords)
    _ = part2_parallel(coords)

    {sync_us, sync_result} = :timer.tc(fn -> part2_sync(coords) end)
    {par_us, par_result} = :timer.tc(fn -> part2_parallel(coords, 50) end)

    IO.puts("Sync:     #{sync_result} squares in #{Float.round(sync_us / 1_000, 2)} ms")
    IO.puts("Parallel: #{par_result} squares in #{Float.round(par_us / 1_000, 2)} ms")
    IO.puts("Speedup:  #{Float.round(sync_us / max(par_us, 1), 2)}x")
  end
end
