def part2(input)
  nums = input.split(/\s+/).map { |e| Integer(e) }
  counts = {}
  for num in nums
    counts[num] = (counts[num] || 0) + 1
  end
  sorted = counts.to_a.sort_by! {|pair| pair[1]}
  return sorted[0, 3].map{|pair| pair[0]}.reduce(:*)
end

sample = "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"

sample_input = sample
actual_input = File.read("day1/input")

puts "Sample: ", part1(sample_input), " expected 93999312"
puts "Actual: ", part1(actual_input)
