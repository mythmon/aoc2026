require_relative "../runner"

class Day4 < DaySolution
  def part1(input)
    input.lines.map { |line| find_best_instrs(line.strip).length }.sum
  end

  #def part2(input)
  #  find_best_instrs(input.strip).length
  #end

  def all_colors
    "roygbv".chars
  end

  def find_best_instrs(barcode)
    to_try = []

    extend_to_try = ->(previous) {
      next_char = barcode[previous.length]
      if next_char == "?"
        all_colors.each { |c| to_try << previous + c }
      else
        to_try << previous + next_char
      end
    }

    extend_to_try.call("")

    budget = 1000000
    while !to_try.empty?
      instrs = to_try.shift
      mult = (1.0 * barcode.length / instrs.length).ceil
      attempt = (instrs * mult)[0, barcode.length]
      match = attempt.chars.zip(barcode.chars).all? { |a, b| a == b || b == "?" }
      return instrs if match
      extend_to_try.call(instrs)
      throw "out of budget" if (budget -= 1) <= 0
    end

    return barcode
  end

  answers part1: 8139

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
    #answer2: 16,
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

