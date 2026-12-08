require 'benchmark'

$stdout.sync = true

class DaySolution
  def self.sample(
    input:,
    name: nil,
    answer1: nil,
    answer2: nil,
    only: false,
    part1_extra_args: {},
    part2_extra_args: {}
  )
    @samples ||= []
    @samples << { name:, input:, answer1:, answer2:, only:, part1_extra_args:, part2_extra_args: }
  end

  def self.answers(part1: nil, part2: nil)
    @answers = { part1:, part2: }
  end

  def self.input
    entry_point_dir = File.dirname(File.expand_path($PROGRAM_NAME))
    @input ||= begin
      File.read(File.join(entry_point_dir, 'input'))
    rescue Errno::ENOENT
      File.read(File.join(entry_point_dir, 'input.txt'))
    end
  end

  def self.call
    any_fails = false
    test_cases = @test_cases || []
    test_cases.each do |tc|
      instance = new
      begin
        instance.instance_exec(&tc[:block])
      rescue StandardError => e
        puts "Error in #{tc[:name]}:"
        any_fails = true
        raise e
      end
    end
    return if any_fails

    samples = @samples || []
    has_only = @samples.any? { |s| s[:only] }
    samples = samples.filter { |s| s[:only] } if has_only

    samples.each_with_index do |sample, i|
      name = sample[:name] || "Sample #{i + 1}"
      parts = ["#{name}:"]

      unless sample[:answer1].nil?
        parts << 'p1'
        parts << run_trial(:part1, sample[:input], sample[:answer1], sample[:part1_extra_args])
      end

      unless sample[:answer2].nil?
        parts << 'p2'
        parts << run_trial(:part2, sample[:input], sample[:answer2], sample[:part2_extra_args])
      end

      puts parts.join(' ')

      break if @failures&.positive?
    end

    return if @failures&.positive?
    return if has_only

    answers = @answers || {}
    if method_defined?(:part1)
      parts = ['Part 1:']
      parts << run_trial(:part1, input, answers[:part1], [])
      puts parts.join(' ')
    end
    if method_defined?(:part2)
      parts = ['Part 2:']
      parts << run_trial(:part2, input, answers[:part2], [])
      puts parts.join(' ')
    end
  end

  def self.run_trial(solver_key, input, expected, extra_args)
    actual = nil
    time = Benchmark.measure do
      instance = new
      actual = instance.public_send(solver_key, input, *extra_args)
    end

    parts = []
    if expected.nil?
      parts << "❔ got #{actual}"
    elsif actual == expected
      parts << '✅'
    elsif expected.is_a?(Proc)
      parts << if expected.call(actual)
        "❔ got #{actual}, maybe"
      else
        "❌ expected <proc>, got #{actual}"
      end
    else
      @failures = (@failures || 0) + 1
      parts << "❌ expected #{expected}, got #{actual}"
    end
    parts.push "(#{(time.real * 1e3).round(1)}ms)"
    parts
  end

  def self.test_case(name, &block)
    @test_cases ||= []
    @test_cases << { name:, block: }
  end

  def assert(condition, message = nil)
    return if condition

    raise "AssertionError: expected #{condition} to be true#{message.nil? ? '' : ": #{message}"}"
  end

  def assert_equal(expected, actual)
    return if expected == actual

    raise "AssertionError: expected #{expected.inspect}, got #{actual.inspect}"
  end
end
