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

      located_names = Set[]
      mentioned_names = {}
      instructions.each do |instr| 
        @instructions[instr.name] = instr 
        located_names << instr.name
        [instr.loc1, instr.loc2].compact.each do |mention| 
          li = (mentioned_names[mention] ||= [])
          li << instr
        end 
      end

      mentioned_names.each_pair do |mention, mentioned_by|
        next if located_names.include?(mention)
        mentioned_by.each do |potential|
          if located_names.include?(potential.name) && potential.type == :relative
            instructions << Instruction.new(name: mention, type: :relative, vec: potential.vec.flip)
          end
        end
      end

      p ["NTMNJP", mentioned_names["NTMNJP"]]

      @locations = {}
      @pending = Set[]
    end

    class NoInstructionError < StandardError
    end

    def get_location(name)
      return @locations[name] if @locations.include?(name)
      if @pending.include?(name)
        raise "found a loop: get_location(#{name.inspect}) with pending #{@pending.inspect}"
      end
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
    solver = EagerSolver.new
    instructions.each { |instr| solver.add_instruction(instr) }
    solver.think_loop
    coords = solver.get_location("SHOVEL")
    raise "shovel not found" if !coords
    "#{coords.x},#{coords.y}"
  end

  def part2(input)
    instructions = parse(input)
    solver = EagerSolver.new

    instructions.each { |instr| solver.add_instruction(instr) }
    solver.think_loop

    grid = Hash.new(false)

    solver.locations.each_value do |coords|
      grid[coords] = true
    end

    found = nil
    for size in 1..100 do
      offsets = [Vec2[size, size], Vec2[-size, size], Vec2[size, -size], Vec2[-size, -size]]
      x = grid.each_key.find { |loc| offsets.all? { |off| grid[loc + off] } }
      found = x if x
      break if found
    end

    if !found
      save_image(grid)
      raise "not found :("
    end

    "#{found.x},#{found.y}"
  end

  def save_image(grid)
    puts "drawing image..."
    x_min, x_max = grid.keys.map(&:x).minmax
    y_min, y_max = grid.keys.map(&:y).minmax
    margin = 20

    width = (x_max - x_min) + margin * 2
    height = (y_max - y_min) + margin * 2
    offset_x = x_min - margin
    offset_y = y_min - margin

    p ({x_min:, x_max:, y_min:, y_max:, width:, height:, offset_x:, offset_y:})

    png = ChunkyPNG::Image.new(width, height, ChunkyPNG::Color::WHITE)
    grid.keys.each do |loc|
      (-5..5).each do |dx|
        (-5..5).each do |dy|
          png[loc.x - offset_x + dx, loc.y - offset_y + dy - 5] = ChunkyPNG::Color::BLACK
        end
      end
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

class EagerSolver
  attr_reader :locations

  def initialize
    @locations = {}
    @pending_instructions = []
  end

  def get_location(name)
    @locations[name]
  end

  def add_instruction(instr)
    if !try_resolve(instr)
      @pending_instructions << instr
      if (inverted = instr.invert)
        @pending_instructions << inverted
      end
    end
  end

  def try_resolve(instr)
    case instr.type
    when :direct
      @locations[instr.name] = instr.coords
      true
    when :relative
      loc_a = @locations[instr.name]
      loc_b = @locations[instr.loc1]
      if !loc_a && loc_b
        @locations[instr.name] = loc_b + instr.vec
        true
      elsif !loc_b && loc_a
        false
      else
        false
      end
    when :between
      center = @locations[instr.name]
      left = @locations[instr.loc1]
      right = @locations[instr.loc2]

      if !center && left && right
        @locations[instr.name] = Point2.midpoint(left, right)
        true
      elsif center && !left && right
        vec = right - center
        @locations[instr.loc2] = center - vec
      elsif center && left && !right
        vec = left - center
        @locations[instr.loc1] = center - vec
      end
    else
      raise "idk how to handle #{instr.type.inspect}"
    end
  end

  def think_loop
    puts "thinking about #{@pending_instructions.length} pending instructions"
    budget = 100
    loop do
      progress = think()
      puts "  resolved #{progress}, #{@pending_instructions.length} still left"
      if progress == 0
        counts = @pending_instructions.map(&:type).tally
        puts "    #{counts}"
      end
      break if progress == 0
      break if (budget -= 1) <= 0
    end
  end

  def think
    progress = 0
    old_pending = @pending_instructions
    @pending_instructions = []
    old_pending.each do |instr|

      if get_location(instr.name) || try_resolve(instr)
        progress += 1
      else
        @pending_instructions << instr
      end 
    end 
    progress
  end
end

Day7.call
