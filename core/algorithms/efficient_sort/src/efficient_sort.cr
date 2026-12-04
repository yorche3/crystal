module EfficientSort
  VERSION = "0.1.0"

  enum Color
    Red
    Black
  end

  class RedBlackNode
    getter key : Int32
    getter count : Int32
    getter color : Color
    getter left : RedBlackNode?
    getter right : RedBlackNode?

    def initialize(@key : Int32)
      @count = 1
      @color = Color::Red
      @left = nil
      @right = nil
    end
  end

  class RedBlackTree
    getter root : RedBlackNode?

    def initialize
      @root = nil
    end
  end

  def self.quick_sort(arr : Array(Int32)?) : Array(Int32)?
    nil
  end

  def self.merge_sort(arr : Array(Int32)?) : Array(Int32)?
    nil
  end

  def self.heap_sort(arr : Array(Int32)?) : Array(Int32)?
    nil
  end

  def self.red_black_tree_sort(arr : Array(Int32)?) : Array(Int32)?
    nil
  end

  def self.heap_build(arr : Array(Int32)) : Array(Int32)?
    nil
  end

  def self.sift_down(arr : Array(Int32), n : Int32, root : Int32) : Array(Int32)?
    nil
  end

  def self.rb_empty : RedBlackTree
    RedBlackTree.new
  end

  def self.rb_insert(tree : RedBlackTree, value : Int32) : Nil
    nil
  end

  def self.rb_to_sequence(tree : RedBlackTree) : Array(Int32)
    [] of Int32
  end
end
