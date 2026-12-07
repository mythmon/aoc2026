require 'minitest/autorun'
require_relative './point'

class VecTest < Minitest::Test
  def test_midpoint
    p1 = Point2[9960, 13817]
    p2 = Point2[10410, 13777]
    assert_equal Point2[10185, 13797], Point2.midpoint(p1, p2)
  end
end
