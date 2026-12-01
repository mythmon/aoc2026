def part1(input)
  nums = input.split.map(&:to_i)
  most_frequent = nums.tally.max_by(3) { |pair| pair[1] }
  most_frequent.map(&:first).reduce(:*)
end

def part2(input)
  nums = input.split.map(&:to_i)
  least_frequent = nums.tally.min_by(3) { |pair| pair[1] }
  least_frequent.map(&:first).reduce(:*)
end

sample_input = <<~INPUT
  57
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
  76
INPUT

actual_input = File.read(File.join(__dir__, "input"))

puts "Part 1"
puts "Sample: #{part1(sample_input)} expected 186276"
puts "Actual: #{part1(actual_input)} expected 392977760"

puts
puts "Part 2"
puts "Sample: #{part2(sample_input)} expected 193050"
puts "Actual: #{part2(actual_input)} expected 93999312"
