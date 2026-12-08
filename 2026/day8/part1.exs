defmodule Day8 do
  def build_string(<<_::binary-size(1513), output::binary-size(16), _::binary>>, _), do: output
  def build_string(string, i) do
    <<_::binary-size(^i-1), content::binary-size(^i), _::binary>> = string
    res = string <> String.reverse(content)
    build_string(res, i+1)
  end

  def part1 do
    seed = "bdmwrvhq"
    build_string(seed, 1)
  end
end

IO.puts("Part 1")
IO.inspect Day8.part1()
