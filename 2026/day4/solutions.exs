defmodule Day4 do
  def part1 do
    total = "input.txt"
    |> File.read!()
    |> String.split()
    |> Enum.map(&String.graphemes/1)
    |> Enum.map(fn l ->
      val = 1..8
      |> Enum.find(fn chunk ->
        chunks = Enum.chunk_every(l, chunk)
        1..chunk
        |> Enum.all?(fn n ->
          non_wildcards = chunks
          |> Enum.map(&Enum.at(&1, n-1, "?"))
          |> Enum.reject(&(&1 == "?"))
          Enum.uniq(non_wildcards)
          |> length() <= 1
        end)
      end)
      val
    end)
    |> Enum.sum()
    IO.inspect(total)
  end

  def part2 do
    line = "input.txt"
    |> File.read!()
    |> String.replace(["\r", "\n"], "")
    |> String.graphemes()

    len = length(line)
    total = 1..len
    |> Enum.find(fn size ->
      chunks = Enum.chunk_every(line, size)
      1..size
      |> Enum.all?(fn n ->
        non_wildcards = chunks
        |> Enum.map(&Enum.at(&1, n-1, "?"))
        |> Enum.reject(&(&1 == "?"))
        Enum.uniq(non_wildcards)
        |> length() <= 1
      end)
    end)

    IO.inspect(total)
  end
end

IO.puts("Part 1")
Day4.part1()

IO.puts("Part 2")
Day4.part2()
