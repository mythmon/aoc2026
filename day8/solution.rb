require_relative '../runner'

class Day8 < DaySolution
  def parse(input)
    seed, start, length = input.strip.lines.map { |line| line.split(": ")[1].strip }
    [seed, start.to_i, length.to_i]
  end

  def part1(input)
    seed, start, length = parse(input)
    acg = Anticryptogram.new(seed)
    acg[start - 1, length]
  end

  def part2(input)
    seed, start, length = parse(input)
    acg = Anticryptogram.new(seed)
    acg[start - 1 + 100000000000000, length]
  end

  answers part1: "ckscvtksgnvtkwks", part2: "kwcgnvvcsgnvtkwc"

  sample(
    answer1: "dceacbed",
    #answer2: "edebcaac",
    input: <<~INPUT
      Seed: abcde
      Password start: 60
      Password length: 8
    INPUT
  )

  test_case "inv_triangle" do
    assert_equal inv_triangle(1), 1
    assert_equal inv_triangle(2).ceil, 2
    assert_equal inv_triangle(3), 2
    assert_equal inv_triangle(4).ceil, 3
    assert_equal inv_triangle(5).ceil, 3
    assert_equal inv_triangle(6), 3
    assert_equal inv_triangle(10), 4
    assert_equal inv_triangle(100_000_000_000_000 + 1573).ceil, 14_142_136
  end

  test_case "anticryptogram from seed" do
    acg = Anticryptogram.new("1234")
    assert_equal "1", acg[0]
    assert_equal "1", acg[0, 1]
    assert_equal "12", acg[0, 2]
    assert_equal "234", acg[1, 3]
  end

  test_case "anticryptogram generated one round" do
    acg = Anticryptogram.new("1234")
    assert_equal "1", acg[4]
    assert_equal "13", acg[4, 2]
  end

  test_case "anticryptogram deep generated" do
    acg = Anticryptogram.new("abcde")
    assert_equal "e", acg[8]
    assert_equal "ed", acg[8, 2]
    assert_equal "c", acg[11]
    assert_equal "caed", acg[11, 4]
  end

  test_case "anticryptogram generated across pages" do
    acg = Anticryptogram.new("abcde")
    assert_equal "caedebcaec", acg[11, 10]
  end
end

def inv_triangle(m)
  (Math.sqrt(2.0 * m.to_f + 0.25) - 0.5)
end

def triangle(n)
  n * (n + 1) / 2
end

class Anticryptogram
  def initialize(seed)
    @seed = seed
  end

  def [](*args)
    idx, len = args
    ret = if args.length == 1
      if idx < @seed.length
        @seed[idx]
      elsif idx == @seed.length
        @seed[0]
      elsif idx == @seed.length + 1
        @seed[2]
      elsif idx == @seed.length + 2
        @seed[1]
      else
        # the index we want is in some generated region A
        #   A's indices are [x, y) where
        #     step is the floor inverse triangle of (idx - @seed.length)
        #       i.e. the number of times the step algorithm needs to run
        #     x is triangle(step)
        #     y is triangle(step + 1)
        step_num = inv_triangle(idx - @seed.length).floor + 1
        region_a_start = triangle(step_num - 1) + @seed.length
        region_a_end = triangle(step_num) + @seed.length
        region_r_start = step_num - 1
        region_r_len = step_num
        region_r_end = region_r_start + region_r_len - 1
        raise "bad index" unless region_a_start <= idx
        raise "bad index" unless region_a_end >= idx

        # that region is a reversed copy of a slice R at [r, s)
        #   [r, s) = [step - 1, step - 1 + step)
        # generate the portion of R that we need via recursive call
        #   by calculating the index in the whole for the region, 
        #   and counting backwards from its end
        region_r = [step_num - 1, step_num]
        r_idx = idx - region_a_start
        self[region_r_end - r_idx]
      end
    elsif args.length == 2
      (idx...(idx + len)).map { |idx| self[idx] }.join
    else
      raise "wrong args #{args.inspect}"
    end

    ret
  end
end

Day8.call
