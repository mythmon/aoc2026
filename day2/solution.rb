require "../runner"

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

  def calc_map()
    order = "roygbv"
    map = {}
    order.chars.each { |a|
      order.chars.each { |b|
        aIndex = order.index(a)
        bIndex = order.index(b)
        if bIndex > aIndex
          dist = bIndex - aIndex
        else
          dist = 6 - (aIndex - bIndex)
        end
        map[[a, b]] = dist
      }
    }
    map
  end

  def part1(input)
    map = calc_map()
    state = "r"
    distance = 0
    input.strip.chars.each { |c|
      d = map[[state, c]]
      puts "c=#{c}, d=#{d}" unless d
      distance += d
      state = c
    }

    distance
  end

  def part2(input)
    map = calc_map()
    ranked = {}
    order = "roygbv"
    order.chars.each { |a|
      ranked[a] = order.chars.map { |b| [b, map[[a, b]]] }.sort_by { |d| -d[1] }
    }
    counts = input.strip.chars.tally
    state = "r"

    rearranged = []
    while counts.any? {|key, val| val > 0} do
      ranked[state].each { |next_color, _dist|
        if (counts[next_color] || 0) > 0
          state = next_color
          rearranged.push next_color
          counts[next_color] -= 1
          break
        end
      }
    end

    rearranged = rearranged.join("")
    part1 rearranged
  end
end

Day2.call
