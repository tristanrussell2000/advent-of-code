frequencies = (File.read!("input.txt") |> String.trim() |> String.graphemes() |> Enum.frequencies())
pattern = String.graphemes("roygbv")
ordered = String.graphemes("rvbgyo")
IO.puts Enum.reduce(ordered, 0, fn target, pos ->
    freq = Map.get(frequencies, target, 0)
    if freq == 0 do
        pos
    else
        curr_pos = rem(pos, 6)
    target_pos = Enum.find_index(pattern, &(&1 == target))
    diff = if curr_pos == target_pos, do: 6, else: rem(target_pos - curr_pos + 6, 6)
    pos + ((freq - 1) * 6) + diff
    end end)
