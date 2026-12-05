require_relative '../runner'

class Day3 < DaySolution
  def parse(input)
    input.split("\n").map { |line| line.chars.map { |c| c == '#' } }
  end

  def each_square(max_size)
    (1...max_size).each do |size|
      corners = [[0, 0], [size, 0], [size, size], [0, size]]
      yield corners
    end
  end

  def part1(input)
    grid = parse(input)
    grid_size = grid.length
    count = 0

    each_square(grid_size) do |corners|
      max_x = corners.map { |x, _y| x }.max
      max_y = corners.map { |_x, y| y }.max
      (grid_size - max_y).times do |y|
        (grid_size - max_x).times do |x|
          count += 1 if corners.all? { |cx, cy| grid[cy + y][cx + x] }
        end
      end
    end

    count
  end

  def each_rotated_square(grid_size)
    (1...grid_size).each do |s1|
      (0...grid_size).each do |s2|
        next if s1 + s2 >= grid_size

        corners = [[s2, 0], [s1 + s2, s2], [s1, s2 + s1], [0, s1]]
        valid = corners.all? do |x, y|
          x.between?(0, grid_size - 1) && y.between?(0, grid_size - 1)
        end
        raise "bad corners grid_size=#{grid_size}, s1=#{s1}, s2=#{s2}, #{corners.inspect}" unless valid

        yield corners
      end
    end
  end

  def part2(input)
    grid = parse(input)
    grid_size = grid.length

    count = 0
    each_rotated_square(grid_size) do |corners|
      max_x = corners.map { |x, _y| x }.max
      max_y = corners.map { |_x, y| y }.max
      (grid_size - max_y).times do |y|
        (grid_size - max_x).times do |x|
          count += 1 if corners.all? { |cx, cy| grid[cy + y][cx + x] }
        end
      end
    end

    count
  end

  answers part1: 377, part2: 1773

  sample(
    answer1: 1,
    input: <<~GRID
      #...#
      .....
      .....
      .....
      #...#
    GRID
  )

  sample(
    answer1: 1,
    input: <<~GRID
      .#..#
      .....
      .....
      .#..#
      .....
    GRID
  )
  sample(
    answer1: 1,
    input: <<~GRID
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
    GRID
  )
  sample(
    answer1: 1,
    input: <<~GRID
      .....
      .....
      .##..
      .##..
      .....
    GRID
  )

  sample(
    answer1: 2,
    input: <<~GRID
      #..#
      .##.
      .##.
      #..#
    GRID
  )

  sample(
    answer1: 2,
    input: <<~GRID
      #...#
      .....
      ..#.#
      .....
      #.#.#
    GRID
  )

  sample(
    answer1: 2,
    input: <<~GRID
      #...#..
      .......
      ..#...#
      .......
      #...#..
      .......
      ..#...#
    GRID
  )

  sample(
    answer1: 2,
    input: <<~GRID
      .##..
      .##.#
      .....
      #.##.
      ..##.
    GRID
  )

  sample(
    answer1: 5,
    input: <<~GRID
      #.#.#
      .....
      #.#.#
      .....
      #.#.#
    GRID
  )

  sample(
    answer1: 30,
    input: <<~GRID
      #####
      #####
      #####
      #####
      #####
    GRID
  )

  sample(
    name: 'p2.1',
    answer2: 1,
    input: <<~GRID
      #...#
      .....
      .....
      .....
      #...#
    GRID
  )

  sample(
    name: 'p2.2',
    answer2: 1,
    input: <<~GRID
      .#...
      ....#
      .....
      #....
      ...#.
    GRID
  )

  sample(
    name: 'p2.3',
    answer2: 1,
    input: <<~GRID
      ..#..
      .....
      #...#
      .....
      ..#..
    GRID
  )

  sample(
    name: 'p2.4',
    answer2: 1,
    input: <<~GRID
      ....#..
      .......
      #......
      .......
      ......#
      .......
      ..#....
    GRID
  )

  sample(
    name: 'p2.5',
    answer2: 6,
    input: <<~GRID
      #..#..#
      .......
      .......
      #..#..#
      .......
      .......
      #..#..#
    GRID
  )

  sample(
    name: 'p2.6',
    answer2: 6,
    input: <<~GRID
      ..#....
      ....#..
      .#....#
      ...#...
      #....#.
      ..#....
      ....#..
    GRID
  )

  sample(
    name: 'p2.7',
    answer2: 5,
    input: <<~GRID
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
    GRID
  )

  sample(
    name: 'full 2x2',
    answer2: 1,
    input: <<~GRID
      ##
      ##
    GRID
  )

  sample(
    name: 'full 3x3',
    answer2: 6,
    input: <<~GRID
      ###
      ###
      ###
    GRID
  )

  sample(
    name: 'full 4x4',
    answer2: 20,
    input: <<~GRID
      ####
      ####
      ####
      ####
    GRID
  )

  sample(
    name: 'full 5x5',
    answer2: 50,
    input: <<~GRID
      #####
      #####
      #####
      #####
      #####
    GRID
  )

  sample(
    name: 'full 7x7',
    answer2: 196,
    input: <<~GRID
      #######
      #######
      #######
      #######
      #######
      #######
      #######
    GRID
  )
end

Day3.call
