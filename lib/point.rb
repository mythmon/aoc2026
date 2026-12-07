class Point2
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
    "{#{@x}, #{@y}}"
  end

  def inspect
    to_s
  end

  def ==(other)
    return false if !other.is_a?(Point2)
    @x == other.x && @y == other.y
  end

  def -(other)
    Vec2[@x - other.x, @y - other.y]
  end

  def +(vec)
    Point2[@x + vec.x, @y + vec.y]
  end

  def self.midpoint(p1, p2)
    x = (p1.x + p2.x) / 2
    y = (p1.y + p2.y) / 2
    new(x, y)
  end

  def hash
    [self.class, @x, @y].hash
  end
end
