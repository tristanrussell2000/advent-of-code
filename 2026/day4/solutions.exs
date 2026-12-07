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

  def read_part2_input do
    "input.txt"
    |> File.read!()
    |> String.replace(["\r", "\n"], "")
    |> String.graphemes()
  end

  def part2(line) do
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

    total
  end

  defp merge_pattern([], pattern), do: pattern
  defp merge_pattern([char | chunk_rest], [pat | pattern_rest]) when char == "?" or pat == "?" or char == pat do
    resolved = if pat == "?", do: char, else: pat
    case merge_pattern(chunk_rest, pattern_rest) do
      :invalid -> :invalid
      merged_rest -> [resolved | merged_rest]
    end
  end
  defp merge_pattern(_, _), do: :invalid

  def part2_better(line) do
    len = length(line)
    1..len
    |> Enum.find(fn size ->
      [first_chunk | remaining_chunks] = Enum.chunk_every(line, size)
      Enum.reduce_while(remaining_chunks, first_chunk, fn chunk, pattern ->
        case merge_pattern(chunk, pattern) do
          :invalid -> {:halt, :invalid}
          updated_pattern -> {:cont, updated_pattern}
        end
      end) != :invalid
    end)
  end

  def part2_stream(line) do
    len = length(line)
    1..len
    |> Enum.find(fn size ->
      {first_chunk, remaining_chunks} = Enum.split(line, size)
      remaining_chunks
      |> Stream.chunk_every(size)
      |> Enum.reduce_while(first_chunk, fn chunk, pattern ->
        case merge_pattern(chunk, pattern) do
          :invalid -> {:halt, :invalid}
          updated_pattern -> {:cont, updated_pattern}
        end
      end) != :invalid
    end)
  end
end

# Benchmark code I had an llm write
defmodule Benchmark do
  # Pass a zero-argument solution function and optionally a repeat count.
  # The solution should return its answer; printing happens outside the timer.
  def run(label, solution, runs \\ 1)
      when is_function(solution, 0) and is_integer(runs) and runs > 0 do
    {times, [result | _]} =
      for _ <- 1..runs do
        :timer.tc(solution)
      end
      |> Enum.unzip()

    IO.inspect(result, label: label)
    average_ms = Enum.sum(times) / runs / 1_000
    best_ms = Enum.min(times) / 1_000
    IO.puts("#{label}: #{Float.round(average_ms, 2)} ms average, #{Float.round(best_ms, 2)} ms best (#{runs} runs)")
    result
  end
end

IO.puts("Part 1")
Day4.part1()

line = Day4.read_part2_input()

Benchmark.run("Part 2 original", fn -> Day4.part2(line) end, 10)
Benchmark.run("Part 2 better", fn -> Day4.part2_better(line) end, 10)
Benchmark.run("Part 3 streaming", fn -> Day4.part2_stream(line) end, 10)


# Compare alternatives with e.g. Benchmark.run("Part 2 alternative", fn -> Day4.part2_alternative(line) end, 3)
