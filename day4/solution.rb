require_relative "../runner"

class Day4 < DaySolution
  def part1(input)
    input.lines.map { |line| find_best_instrs(line.strip).length }.sum
  end

  def part2(input)
    barcode = input.gsub(/[^roygbv?]/, "")
    find_best_instrs(barcode).length
  end

  def all_colors
    "roygbv".chars
  end

  def find_best_instrs(barcode)
    for l in 1..barcode.length
      instrs = find_best_instrs_len(barcode, l)
      return instrs if instrs
    end
    throw "nothing found" 
  end

  def find_best_instrs_len(barcode, len)
    buckets = (0..(len - 1)).map { nil }

    barcode.chars.each_with_index do |barcode_char, i|
      bucket_idx = i % len
      if barcode_char == "?"
        # if the bucket is nil, it stays nil
        # if the bucket is non-nil, then barcode_char is compatible
        next
      else
        if buckets[bucket_idx] == nil
          # unclaimed
          buckets[bucket_idx] = barcode_char
        elsif buckets[bucket_idx] == barcode_char
          # match
          next
        else
          # mismatch, so this length won't work
          return nil
        end
      end
    end 

    buckets.map { |b| b == nil ? all_colors.sample : b }.join
  end

  answers part1: 8139, part2: 1687

  sample(input: "rgbrgbrgbr", answer1: 3)
  sample(input: "?rv", answer1: 2 )
  sample(input: "o??v???y", answer1: 5)
  sample(input: "??bg?v??", answer1: 4)
  sample(input: "??b?????", answer1: 1)
  sample(input: "???", answer1: 1)

  sample(
    name: "full1",
    answer1: 16,
    input: <<~INPUT
      rgbrgbrgbr
      ?rv
      o??v???y
      ??bg?v??
      ??b?????
      ???
    INPUT
  )

  sample(
    name: "sample 2",
    answer2: 16,
    input: <<~INPUT
      rro??
      ?g
      ?g???
      ??r?????
      ??g?
      ??
      yy?v?o
      ???v
      b?g??
      ?y??v?or
      ????r?o
      ??
      ?????
      ?r??v?r
    INPUT
  )
end

Day4.call

