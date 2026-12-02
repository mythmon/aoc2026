require_relative "../runner"

class Day2 < DaySolution
  sample input: "obbvb", answer1: 16
  sample input: "roygbv", answer1: 11
  sample input: "vbgyor", answer1: 30
  sample input: "vvvvvv", answer1: 35
  sample input: "rybryb", answer2: 32
  sample input: "vrvbvg", answer2: 33
  sample input: "groovyyoyo", answer2: 55
  sample input: "roygbvroygbvroygbv", answer2: 103

  answers part1: 3315, part2: 5407

  def calc_map
    order = "roygbv"
    map = {}
    order.chars.each_with_index do |from, from_index|
      order.chars.each_with_index do |to, to_index|
        map[[from, to]] = if to_index > from_index
          to_index - from_index
        else
          order.length - (from_index - to_index)
        end
      end
    end
    map
  end

  def part1(input)
    map = calc_map
    state = "r"

    input.strip.each_char.sum do |color|
      dist = map.fetch([state, color])
      state = color
      dist
    end
  end

  def part2(input)
    map = calc_map
    ranked = {}
    order = "roygbv"
    order.chars.each do |from|
      ranked[from] = order.chars
        .map { |to| [to, map.fetch([from, to])] }
        .sort_by { |_color, distance| - distance }
        .map(&:first)
    end
    counts = input.strip.chars.tally
    state = "r"

    rearranged = []
    while counts.any? { |_color, count| count.positive? }
      next_color = ranked.fetch(state).find do |color|
        counts.fetch(color, 0).positive?
      end
      rearranged << next_color * counts[next_color]
      counts[next_color] = 0
      state = next_color
    end

    part1(rearranged.join)
  end
end

Day2.call
