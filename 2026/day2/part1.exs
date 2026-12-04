pattern = String.to_charlist("roygbv")
len = length(pattern)
IO.puts (File.read!("input.txt")
|> String.trim()
|> String.to_charlist()
|> Enum.reduce(0, fn target, pos ->
         steps = Enum.find(0..(len-1), fn offset -> Enum.at(pattern, rem(pos + offset, len)) == target end)
    pos + steps + 1 end)
) - 1
