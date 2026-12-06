require_relative '../runner'
require 'json'

class Day6 < DaySolution
  def parse(input)
    input.lines.flat_map do |line|
      src, dsts = line.strip.split('-', 2)
      dsts.split(',').map { |dst| { src: src.to_i, dst: dst.to_i } }
    end
  end

  def part1(input)
    connections = parse(input)
    graph = {}
    connections.each do |c|
      (graph[c[:src]] ||= Set[]) << c[:dst]
      (graph[c[:dst]] ||= Set[]) << c[:src]
    end

    while graph.size > 1
      before = graph.size
      graph.entries
        .filter { |_src, dsts| dsts.length < 4 }
        .each do |src, dsts|
          graph.delete(src)
          dsts.each { |dst| graph[dst].delete(src) }
        end
      raise 'graph did not shrink' if graph.size >= before
    end

    graph.keys.first
  end

  def part2(input, *extra)
    coords = extra[0] || [[47, 30], [29, 59], [56, 35]]
    target_id = extra[1] || 2026

    connections = parse(input)
    graph = {}
    connections.each do |c|
      (graph[c[:src]] ||= Set[]) << c[:dst]
      (graph[c[:dst]] ||= Set[]) << c[:src]
    end

    node_positions = {}
    seen = Set[]

    # find a corner, arbitrarily assign it 0,0
    first_corner = graph.entries
      .map { |src, dsts| { src:, dsts: } }
      .find { |c| c[:dsts].length == 2 && c[:src] != target_id }
    node_positions[first_corner[:src]] = { x: 0, y: 0 }
    seen << first_corner[:src]

    # arbitrarily assign its neighbors 1,0 and 0,1
    assert_eq first_corner[:dsts].length, 2
    # a-frontier <- assign the corner's neighbors
    first_neighbors = first_corner[:dsts].to_a
    node_positions[first_neighbors[0]] = { x: 0, y: 1 }
    node_positions[first_neighbors[1]] = { x: 1, y: 0 }

    a_frontier = first_corner[:dsts]
    loop do
      seen_size_before = seen.size
      # find the b-frontier based on the a-frontier's neighbors
      b_frontier = Set[]
      a_frontier.each do |a_idx|
        graph[a_idx].each { |b_idx| b_frontier << b_idx unless seen.include?(b_idx) }
        seen << a_idx
      end
      # break if the b-frontier is empty
      break if b_frontier.empty?

      # for each node in the b-frontier
      b_frontier.each do |idx|
        a_frontier_neighbors = graph[idx].to_a.filter { |neighbor| a_frontier.include?(neighbor) }
        # if it is neighbors with A and B from the a-frontier
        if a_frontier_neighbors.length == 2
          # the node's position is:
          #   the x of the node with the smaller y
          #   the y of the node with the smaller x
          node_a = node_positions[a_frontier_neighbors[0]]
          node_b = node_positions[a_frontier_neighbors[1]]
          node_positions[idx] = if node_a[:y] < node_b[:y]
            { x: node_a[:x], y: node_b[:y] }
          else
            { x: node_b[:x], y: node_a[:y] }
          end
        elsif a_frontier_neighbors.length == 1
          # else it is at the edge
          #   it's position is
          #     x: 0 if the parent's x is 0, otherwise parent.x + 1
          #     y: 0 if the parent's y is 0, otherwise parent.y + 1
          node_a = node_positions[a_frontier_neighbors[0]]
          node_positions[idx] = if node_a[:x].zero?
            { x: 0, y: node_a[:y] + 1 }
          else
            { x: node_a[:x] + 1, y: 0 }
          end
        else
          raise "Found a node off the frontier? id=#{idx}"
        end
      end

      # a-frontier <- b-frontier
      a_frontier = b_frontier

      raise 'did not make progress' if seen_size_before >= seen.size
    end

    ops = %i[nop rot rot rot flip rot rot rot]

    offset = ops.each do |op|
      case op
      when :rot
        node_positions.transform_values! { |pos| { x: pos[:y], y: -pos[:x] } }
      when :flip
        node_positions.transform_values! { |pos| { x: -pos[:x], y: pos[:y] } }
      end

      a1, a2, a3 = [1, 2, 3].map { |id| node_positions[id] }
      e1, e2, e3 = coords.map { |x, y| { x:, y: } }
      offset = { x: a1[:x] - e1[:x], y: a1[:y] - e1[:y] }

      # offset everything so a1 and e1 line up
      a1 = { x: a1[:x] - offset[:x], y: a1[:y] - offset[:y] }
      a2 = { x: a2[:x] - offset[:x], y: a2[:y] - offset[:y] }
      a3 = { x: a3[:x] - offset[:x], y: a3[:y] - offset[:y] }

      # check if it matches
      assert_eq a1, e1 # because that's what the vec offset did
      break offset if a2 == e2 && a3 == e3
    end

    target = node_positions[target_id]
    "#{target[:x] - offset[:x]},#{target[:y] - offset[:y]}"
  end

  answers part1: 1252, part2: '42,40'

  sample(
    answer1: 6,
    answer2: '12,22',
    part2_extra_args: [[[11, 20], [10, 22], [12, 20]], 7],
    input: <<~INPUT
      7-8
      6-9,8
      1-4,6
      5-7,6,2
      9-2,4
      3-1
      8-3
    INPUT
  )
end

Day6.call
