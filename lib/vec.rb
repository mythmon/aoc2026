class Vec2
  attr_accessor :x, :y
  private_class_method :new

  def initialize(x, y)
    @x = x
    @y = y
  end

  def self.[](x, y)
    new(x, y)
  end

  def to_s
    "(#{@x}, #{@y})"
  end

  def inspect
    to_s
  end

  def ==(other)
    return false if !other.is_a?(Vec2)
    @x == other.x && @y == other.y
  end

  def -(other)
    Vec2[@x - other.x, @y - other.y]
  end

  def +(other)
    Vec2[@x + other.x, @y + other.y]
  end

  def rotate(direction)
    case direction
    when :cw
      Vec2[@y, -@x]
    when :ccw
      Vec2[-@y, @x]
    when :half
      Vec2[-@y, -@x]
    else
      raise "Unknown rotation #{direction}"
    end
  end

  def flip(direction = :both)
    case direction
    when :x
      Vec2[-@x, @y]
    when :y
      Vec2[@x, -@y]
    when :both
      Vec2[-@x, -@y]
    else
      raise "Unknown flip #{direction}"
    end
  end

  def length
    Math.sqrt(@x ** 2.0 + @y ** 2.0)
  end

  def *(scalar)
    Vec2[@x * scalar, @y * scalar]
  end

  def /(scalar)
    Vec2[@x / scalar, @y / scalar]
  end

  def normalize
    d = self.length
    Vec2[@x / d, @y / d]
  end
end
