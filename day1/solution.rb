require_relative '../runner'

class Day1 < DaySolution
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

  answers part1: 392_977_760, part2: 93_999_312

  sample(
    answer1: 186_276,
    answer2: 193_050,
    input: '57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76'
  )
end

Day1.call
