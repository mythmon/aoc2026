require_relative '../runner'

class Day5 < DaySolution
  def parse(input)
    buttons = []
    acc = ''
    state = :whitespace
    input.chars.each do |c|
      case [state, c]
      in [:whitespace, /\s/]
        # continue
      in [:whitespace, '[']
        state = :button
      in [:button, ']']
        state = :whitespace
        buttons << acc
        acc = ''
      in [:button, *rest]
        acc << c
      else
        raise "not cool #{state.inspect}, #{c.inspect}"
      end
    end
    buttons.map { |b| parse_button(b) }
  end

  def parse_button(str)
    case str
    in /^\d+$/
      { type: :basic, value: Integer(str) }
    in /^(\d+)->(\d+)$/
      { type: :replace, from: Integer($1), to: Integer($2) }
    in %r{/(\d+)}
      { type: :divide, value: Integer($1) }
    in /\*(\d+)/
      { type: :multiply, value: Integer($1) }
    in 'bksp'
      { type: :backspace }
    in 'oct'
      { type: :octal }
    else
      raise "could not parse button text #{s}"
    end
  end

  def format_button(button)
    case button
    in { type: :basic, value: }
      "[#{value}]"
    in { type: :replace, from:, to: }
      "[#{from}->#{to}]"
    in { type: :divide, value: }
      "[/#{value}]"
    in { type: :multiply, value: }
      "[*#{value}]"
    in { type: :backspace }
      '[bksp]'
    in { type: :octal }
      '[oct]'
    else
      raise "could not format button #{button.inspect}"
    end
  end

  def apply_button(current, button, max_digits: nil)
    applied = case button
    in { type: :basic, value: }
      Integer("#{current}#{value}".sub(/^0+/, ''))
    in { type: :replace, from:, to: }
      return to if current.nil? || current == ''

      Integer(current.to_s.gsub(from.to_s, to.to_s))
    in { type: :divide, value: }
      return current if current.nil? || current == ''

      current / value
    in { type: :multiply, value: }
      return current if current.nil? || current == ''

      current * value
    in { type: :backspace }
      return current if current.nil? || current == ''

      current / 10
    in { type: :octal }
      return current if current.nil? || current == ''

      current.to_s(8).to_i
    else
      raise "could not apply button #{button.inspect} to #{current.inspect}"
    end
    return current if max_digits && applied >= 10 ** max_digits

    applied
  end

  def apply_all(buttons)
    screen = nil
    buttons.each { |button| screen = apply_button(screen, button) }
    screen || 0
  end

  def part1(input)
    buttons = parse(input)

    combinations = [[]]
    (1..3).each do |l|
      combinations.concat(
        combinations
          .filter { |d| d.length == l - 1 }
          .flat_map { |c| buttons.map { |b| [*c, b] } },
      )
    end

    found = Set[]
    combinations.each { |seq| found << apply_all(seq) }
    found.map { |v| v || 0 }.sum
  end

  def part2(input)
    buttons = parse(input)
    nursery = Set[0]
    seen  = Set[]

    until nursery.empty?
      v = nursery.take(1).first
      nursery.delete(v)
      next unless seen.add?(v)

      buttons
        .map { |b| apply_button(v, b, max_digits: 4) || 0 }
        .to_set
        .filter { |v| !seen.include?(v) }
        .each { |v| nursery << v }
    end

    seen.sum
  end

  sample(
    input: '[9] [*9] [/2] [1->9] [oct] [bksp]',
    answer1: 4_268,
    answer2: 35_332_647,
  )

  answers part1: 21_505, part2: 39_105_514

  test_case 'basic parsing' do
    assert_equal parse('[9]'), [{ type: :basic, value: 9 }]
    assert_equal parse('[1->2]'), [{ type: :replace, from: 1, to: 2 }]
    assert_equal parse('[/2]'), [{ type: :divide, value: 2 }]
    assert_equal parse('[*3]'), [{ type: :multiply, value: 3 }]
    assert_equal parse('[bksp]'), [{ type: :backspace }]
    assert_equal parse('[oct]'), [{ type: :octal }]
  end

  test_case 'basic application' do
    assert_equal apply_button(nil, { type: :basic, value: 9 }), 9
    assert_equal apply_button(9, { type: :replace, from: 9, to: 8 }), 8
    assert_equal apply_button(8, { type: :divide, value: 2 }), 4
    assert_equal apply_button(4, { type: :multiply, value: 50 }), 200
    assert_equal apply_button(200, { type: :backspace }), 20
    assert_equal apply_button(20, { type: :octal }), 24
  end

  test_case 'apply_button max digits' do
    assert_equal apply_button(9999, { type: :basic, value: 9 }, max_digits: 4), 9999
    assert_equal apply_button(8192, { type: :multiply, value: 2 }, max_digits: 4), 8192
    assert_equal apply_button(8192, { type: :octal }, max_digits: 4), 8192
  end

  examples = [
    { expected: 0, input: '' },
    { expected: 1, input: '[9][oct][bksp]' },
    { expected: 2, input: '[9][/2][/2]' },
    { expected: 4, input: '[9][/2]' },
    { expected: 5, input: '[9][oct][/2]' },
    { expected: 8, input: '[9][*9][bksp]' },
    { expected: 9, input: '[9]' },
    { expected: 11, input: '[9][oct]' },
    { expected: 13, input: '[9][oct][oct]' },
    { expected: 36, input: '[9][/2][*9]' },
    { expected: 40, input: '[9][*9][/2]' },
    { expected: 49, input: '[9][9][/2]' },
    { expected: 81, input: '[9][*9]' },
    { expected: 89, input: '[9][*9][1->9]' },
    { expected: 99, input: '[9][9]' },
    { expected: 119, input: '[9][oct][9]' },
    { expected: 121, input: '[9][*9][oct]' },
    { expected: 143, input: '[9][9][oct]' },
    { expected: 729, input: '[9][*9][*9]' },
    { expected: 819, input: '[9][*9][9]' },
    { expected: 891, input: '[9][9][*9]' },
    { expected: 999, input: '[9][9][9]' },
  ]
  examples.each_with_index do |example, i|
    test_case "example sequence #{i} (#{example[:input].inspect})" do
      buttons = parse(example[:input])
      screen = apply_all(buttons)
      assert_equal (screen || 0), example[:expected]
    end
  end
end

Day5.call
