require "benchmark"

class DaySolution
  def self.sample(input:, name: nil, answer1: nil, answer2: nil)
    @samples ||= []
    @samples.push({name:, input:, answer1:, answer2:})
  end

  def self.answers(part1: nil, part2: nil)
    @answers = {part1:, part2:}
  end

  def self.input
    entry_point_dir = File.dirname(File.expand_path($PROGRAM_NAME))
    @input ||= File.read(File.join(entry_point_dir, "input"))
    @input
  end

  def self.call
    @samples.each_with_index { |sample, i|
      name = sample[:name] || "Sample #{i + 1}"
      parts = ["#{name}:"]

      if !sample[:answer1].nil?
        parts << "p1"
        parts << self.run_trial(:part1, sample[:input], sample[:answer1])
      end

      if sample[:answer2]
        parts << "p2"
        parts << self.run_trial(:part2, sample[:input], sample[:answer2])
      end

      puts parts.join(" ")
    }

    instance = self.new

    @answers ||= {}
    if self.instance_methods.include?(:part1)
      parts = ["Part 1:"]
      parts << self.run_trial(:part1, input, @answers[:part1])
      puts parts.join(" ")
    end
    if self.instance_methods.include?(:part2)
      parts = ["Part 2:"]
      parts << self.run_trial(:part2, input, @answers[:part2])
      puts parts.join(" ")
    end
  end

  def self.run_trial(solver_key, input, expected)
    actual = nil
    time = Benchmark.measure do
      instance = self.new
      actual = instance.send(solver_key, input)
    end

    parts = []
    if !expected.nil?
      if actual == expected
        parts.push("✅")
      else
        parts.push("❌, expected #{expected}, got #{actual}")
      end
    else
      parts.push("❔: got #{actual}")
    end
    parts.push "(#{(time.real * 1e6).round(0)}µs)"
    parts
  end
end

