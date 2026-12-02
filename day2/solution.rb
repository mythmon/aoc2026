samples = [
  {:input => "obbvb", :answer1 => 16},
  {:input => "roygbv", :answer1 => 11},
  {:input => "vbgyor", :answer1 => 30},
  {:input => "vvvvvv", :answer1 => 35},
  {:input => "rybryb", :answer2 => 32},
  {:input => "vrvbvg", :answer2 => 33},
  {:input => "groovyyoyo", :answer2 => 55},
  {:input => "roygbvroygbvroygbv", :answer2 => 103},
]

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

real = {:name => "real", :input => File.read(File.join(__dir__, "input")), :answer1 => 3315, :answer2 => 5407}

puts "Part 1"
for trial in samples + [real] do
  next unless trial[:answer1] || trial[:name]
  actual = part1(trial[:input])
  if trial[:answer1]
    puts "#{trial[:name] || trial[:input]} => #{actual} (expected #{trial[:answer1]} - #{actual == trial[:answer1] ? "ok" : "er"})"
  else
    puts "#{trial[:name] || trial[:input]} => #{actual}"
  end
end

puts ""
puts "Part 2"
for trial in samples + [real] do
  next unless trial[:answer2] || trial[:name]
  actual = part2(trial[:input])
  if trial[:answer2]
    puts "#{trial[:name] || trial[:input]} => #{actual} (expected #{trial[:answer2]} - #{actual == trial[:answer2] ? "ok" : "er"})"
  else
    puts "#{trial[:name] || trial[:input]} => #{actual}"
  end
end
