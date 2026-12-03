require_relative "../runner"
require "json"

class Day1 < DaySolution
  def parse(s)
    s.split("\n").map{|line| line.chars.map { |c| c == "#" } }
  end

  def part1(input)
    grid = parse(input)

    grid_size = grid.length

    count = 0
    for y in 0..grid_size do
      for x in 0..grid_size do
        max_size = grid_size - [x, y].max
        for s in 1..(max_size - 1) do
          corners = [[x, y], [x + s, y], [x, y + s], [x + s, y + s]]
          if corners.all? { |cx, cy| grid[cy][cx] }
            count += 1
          end
        end
      end
    end

    count
  end

  def part2(input)
    grid = parse(input)

    grid_size = grid.length

    count = 0
    for y in 0..grid_size do
      for x in 0..grid_size do
        # this can definitely be better...
        max_size = grid_size
        for s1 in 1..max_size do
          for s2 in 0..max_size do
            corners = [[x, y], [x + s1, y + s2], [x + s1 - s2, y + s2 + s1], [x - s2, y + s1]]

            if corners.all? do |cx, cy|
              cx >= 0 &&
                cx < grid_size &&
                cy >= 0 &&
                cy < grid_size &&
                grid[cy][cx]
            end
              count += 1
            end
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

Day1.call
