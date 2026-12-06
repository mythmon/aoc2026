require 'minitest/autorun'
require_relative './vec'

class VecTest < Minitest::Test
  def assert_float_equal(expected, actual, epsilon: 1e-6)
    diff = (expected - actual).abs
    if diff > epsilon
      assert_equal expected, actual, "expected to be equal within epsilon=#{epsilon}"
    end

  end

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

  def test_new_is_private
    begin
      Vec2.new(3, 4)
      assert false, 'Vec2.new was not private'
    rescue NoMethodError
      assert true
    end
  end

  def test_length
    assert_equal Vec2[3.0, 4.0].length, 5.0
  end

  def test_mult_div
    assert_equal Vec2[10, 4], Vec2[5, 2] * 2
    assert_equal Vec2[4, 2], Vec2[8, 4] / 2
  end

  def test_normalize
    s = 5.0
    v = Vec2[s * Math.sqrt(3), s]
    assert_float_equal 2 * s, v.length
    n = v.normalize
    assert_float_equal 1.0, n.length
  end
end
