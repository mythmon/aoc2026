require_relative "../runner"
require "json"

class Day3 < DaySolution
  def parse(s)
    s.split("\n").map{|line| line.chars.map { |c| c == "#" } }
  end

  def gen_squares(max_size, &block)
    for size in 1..(max_size - 1)
      corners = [[0, 0], [size, 0], [size, size], [0, size]]
      block.call corners
    end
  end

  def part1(input)
    grid = parse(input)

    grid_size = grid.length

    count = 0

    gen_squares(grid_size) do |corners|
      max_x = corners.map{|x, y| x}.max
      max_y = corners.map{|x, y| y}.max
      for y in 0..(grid_size - max_y - 1) do
        for x in 0..(grid_size - max_x - 1) do
          if corners.all? { |cx, cy| grid[cy + y][cx + x] }
            count += 1
          end
        end
      end
    end

    count
  end

  def gen_rot_corners(grid_size, &block)
    for s1 in 1..(grid_size - 1) do
      for s2 in 0..(grid_size - 1) do
        next if s1 + s2 >= grid_size
        corners = [[s2, 0], [s1 + s2, s2], [s1, s2 + s1], [0, s1]]
        throw "bad corners grid_size=#{grid_size}, s1=#{s1}, s2=#{s2}, #{JSON.generate(corners)}" unless corners.all? { |x, y| x >= 0 && x < grid_size && y >= 0 && y < grid_size }

        block.call corners
      end
    end
  end

  def part2(input)
    grid = parse(input)
    grid_size = grid.length

    count = 0
    gen_rot_corners(grid_size) do |corners|
      max_x = corners.map{|x, y| x}.max
      max_y = corners.map{|x, y| y}.max
      for y in 0..(grid_size - max_y - 1) do
        for x in 0..(grid_size - max_x - 1) do
          if corners.all? { |cx, cy| grid[cy + y][cx + x] }
            count += 1
          end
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
    name: "p2.1",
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
    name: "p2.2",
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
    name: "p2.3",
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
    name: "p2.4",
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
    name: "p2.5",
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
    name: "p2.6",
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
    name: "p2.7",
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
    name: "full 2x2",
    answer2: 1,
    input: <<~GRID
      ##
      ##
    GRID
  )

  sample(
    name: "full 3x3",
    answer2: 6,
    input: <<~GRID
      ###
      ###
      ###
    GRID
  )

  sample(
    name: "full 4x4",
    answer2: 20,
    input: <<~GRID
      ####
      ####
      ####
      ####
    GRID
  )

  sample(
    name: "full 5x5",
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
    name: "full 7x7",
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
