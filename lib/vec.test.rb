require 'minitest/autorun'
require_relative './vec'

class VecTest < Minitest::Test
  def test_to_s
    v = Vec2[3, 4]
    assert_equal '(3, 4)', v.to_s
  end

  def test_access
    v1 = Vec2[1, 2]
    v2 = Vec2[3, 4]
    v2.y = 5
    v3 = Vec2[v1.x + v2.x, v1.y + v2.y]
    assert_equal 4, v3.x
    assert_equal 7, v3.y
  end

  def test_add
    v1 = Vec2[1, 3]
    v2 = Vec2[2, 4]
    assert_equal Vec2[3, 7], v1 + v2
  end

  def test_subtract
    v1 = Vec2[1, 3]
    v2 = Vec2[2, 4]
    assert_equal Vec2[-1, -1], v1 - v2
  end

  def test_rotate
    v = Vec2[3, 4]
    assert_equal Vec2[4, -3], v.rotate(:cw)
    assert_equal Vec2[-4, 3], v.rotate(:ccw)
    assert_equal Vec2[-4, -3], v.rotate(:half)
  end

  def test_flip
    v = Vec2[3, 4]
    assert_equal Vec2[-3, 4], v.flip(:x)
    assert_equal Vec2[3, -4], v.flip(:y)
    assert_equal Vec2[-3, -4], v.flip(:both)
  end
end
