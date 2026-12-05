defmodule Day5 do
  defp proc("oct", val) do
    val
    |> Integer.digits(8)   #=> [1, 7, 3]
    |> Integer.undigits()
  end
  defp proc("bksp", val), do: div(val, 10)
  defp proc("*" <> mul, val), do: val * String.to_integer(mul)
  defp proc("/" <> div, val), do: Integer.floor_div(val, String.to_integer(div))
  defp proc(<<f, "->", r>>, val) do
    {find, replace} = {f - ?0, r - ?0}
    val
    |> Integer.digits()
    |> Enum.map(fn
      ^find -> replace
      digit -> digit
    end)
    |> Integer.undigits()
  end
  defp proc(append, val), do: val * 10 + String.to_integer(append)

  defp find(options, curr, seen \\ MapSet.new()) do
    if MapSet.member?(seen, curr) do
      seen
    else
      Enum.reduce(options, MapSet.put(seen, curr), fn option, seen ->
        case proc(option, curr) do
          next when next >= 10_000 -> seen
          next -> find(options, next, seen)
        end
      end)
    end
  end
  def part2 do
    "input.txt"
    |> File.read!()
    |> String.split()
    |> Enum.map(fn str -> String.replace(str, ~r/[\[\]]/, "") end)
    |> find(0)
    |> Enum.uniq()
    |> Enum.sum()
  end
end

IO.puts("Part 2")
IO.inspect Day5.part2()
