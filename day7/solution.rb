require 'debug'
require 'chunky_png'
require_relative '../runner'
require_relative '../lib/vec'
require_relative '../lib/point'

class Day7 < DaySolution
  class Location
    attr_accessor :name, :known, :location

    def initialize(name)
      @name = name
      @known = false
      @location = nil
    end
  end

  class Instruction
    attr_accessor :name, :type, :coords, :loc1, :loc2, :vec, :inverted

    def initialize(name:, type:, coords: nil, loc1: nil, loc2: nil, vec: nil, inverted: false)
      @name = name
      @type = type
      @coords = coords
      @loc1 = loc1
      @loc2 = loc2
      @vec = vec
      @inverted = inverted
    end

    def invert
      case @type
      when :relative
        Instruction.new(name: @loc1, type: :relative, vec: @vec.flip(:both), loc1: @name, inverted: true)
      when :between
        nil
      when :direct
        p self
        raise "Should not be trying to invert a :direct instruction"
      else
        raise "Don't know how to invert #{@type}"
      end
    end
  end

  def parse(input)
    input.lines.map(&:strip).map do |line|
      case line
      in /^([A-Z]+) is at (\d+),(\d+)$/
        Instruction.new(name: $1, type: :direct, coords: Point2[$2.to_i, $3.to_i])
      in /^([A-Z]+) is ([\d\+\-]+),([\d\+\-]+) from ([A-Z]+)$/
        Instruction.new(name: $1, type: :relative, vec: Vec2[$2.to_i, $3.to_i], loc1: $4)
      in /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/
        Instruction.new(name: $1, type: :between, loc1: $2, loc2: $3)
      else
        raise "Don't know how to parse #{line}"
      end
    end
  end

  class Solver
    def initialize(instructions)
      @instructions = {}
      instructions.each { |instr| @instructions[instr.name] = instr }
      @locations = {}
      @pending = Set[]
    end

    class NoInstructionError < StandardError
    end

    def get_location(name)
      return @locations[name] if @locations.include?(name)
      return nil if @pending.include?(name)
      @pending.add(name)

      instruction = @instructions[name]
      raise NoInstructionError.new("instruction not found for #{name}") if instruction.nil?

      @locations[name] = case instruction.type
      when :direct
        instruction.coords
      when :relative
        coords = get_location(instruction.loc1)
        return nil if coords.nil?
        coords + instruction.vec
      when :between
        coords1 = get_location(instruction.loc1)
        return nil if coords1.nil?
        coords2 = get_location(instruction.loc2)
        return nil if coords2.nil?
        Point2.midpoint(coords1, coords2)
      else
        raise "can't use instruction type #{instruction.type.inspect} for #{name}"
      end

      return @locations[name] if @locations.include?(name)
      raise "location #{name} could not be resolved"
    end
  end

  def part1(input)
    instructions = parse(input)
    solver = Solver.new(instructions)
    coords = solver.get_location("SHOVEL")
    "#{coords.x},#{coords.y}"
  end

  def part2(input)
    instructions = parse(input)
    solver = Solver.new(instructions)

    grid = Hash.new(false)

    next_instructions = instructions
    not_found = Set[]
    found_count = 0
    found_inverted_count = 0
    found_names = Set[]
    while !next_instructions.empty?
      ins = next_instructions
      next_instructions = []
      instructions.each do |instr|
        next if found_names.add?(instr.name).nil?
        begin
          debugger if instr.name == "DSFDNF"
          coords = solver.get_location(instr.name)
          if coords
            grid[coords] = true
            found_count += 1
            found_inverted_count += 1 if instr.inverted
          else
            not_found << instr
          end
        rescue Solver::NoInstructionError => e
          debugger if instr.type == :direct

          inv = instr.invert
          next_instructions << inv if inv
        end
      end
    end

    found = nil
    for size in 1..100 do
      offsets = [Vec2[size, size], Vec2[-size, size], Vec2[size, -size], Vec2[-size, -size]]
      x = grid.each_key.find { |loc| offsets.all? { |off| grid[loc + off] } }
      found = x if x
      break if found
    end

    if !found
      puts "found: #{found_count}"
      puts "  found inverted: #{found_inverted_count}"
      puts "not found: #{not_found.length}"
      save_image(grid)
      raise "not found :("
    end

    "#{found.x},#{found.y}"
  end

  def save_image(grid)
    puts "drawing image..."
    x_min, x_max = grid.keys.map(&:x).minmax
    y_min, y_max = grid.keys.map(&:y).minmax

    png = ChunkyPNG::Image.new(x_max - x_min + 1, y_max - y_min + 1, ChunkyPNG::Color::WHITE)
    grid.keys.each do |loc|
      png[loc.x - x_min, loc.y - y_min] = ChunkyPNG::Color::BLACK
    end
    png.save('day6-part2.png', :interlace => true)
    puts "done saving image"
  end

  answers part1: '13594,15978'

  sample(
    answer1: "10185,13797",
    input: <<~INSTR
      A is at 10606,13707
      B is +17,-161 from A
      C is -91,+60 from D
      E is at 10379,13888
      G is +0,-0 from H
      SHOVEL is between F and C
      F is at 9960,13817
      D is between E and B
    INSTR
  )
end

Day7.call
