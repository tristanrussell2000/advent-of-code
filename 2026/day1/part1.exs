IO.puts "input.txt" |> File.read!() |> String.split() |> Enum.frequencies_by(&String.to_integer/1) |> Enum.sort_by(&elem(&1, 1), :desc) |> Enum.take(3) |> Enum.map(&elem(&1, 0)) |> Enum.product()
