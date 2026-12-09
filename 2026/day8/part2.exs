defmodule Day8 do
  def smallest_n(x) do
    ((-1 + :math.sqrt(1 + 8 * x)) / 2)
    |> Float.ceil()
    |> trunc()
  end

  def t(n) do
    div(n * (n+1), 2)
  end

  def find(i) when i <= 8, do: i
  def find(i) do
    prev_starting_point = smallest_n(i-8)
    i_copied_from = prev_starting_point + t(prev_starting_point) + 8 - i
    find(i_copied_from)
  end

  def part2 do
    seed = "bdmwrvhq"
    find(100_000_000_000_000 + 1514)
    1..16
    |> Enum.map(fn d ->
      i = find(100_000_000_000_000 + 1514 + d-1)
      String.at(seed, i-1)
    end)
    |> Enum.join()
  end
end

IO.puts("Part 2")
IO.inspect Day8.part2()
