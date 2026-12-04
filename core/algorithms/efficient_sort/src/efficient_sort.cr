# Contrato del modulo: quick_sort y heap_sort ordenan en el sitio y devuelven el
# mismo arreglo; merge_sort y red_black_tree_sort devuelven otro arreglo y no
# tocan el de entrada. nil es ausencia y devuelve nil; [] es presencia.
# heap_build y sift_down son la superficie de prueba del heap y sift_down exige
# 0 <= root < n <= size: si no se cumple devuelve nil sin mutar.
module EfficientSort
  VERSION = "0.1.0"

  enum Color
    Red
    Black
  end

  # Nodo propio del modulo: cada clave distinta crea un nodo y un duplicado solo
  # incrementa count. El color describe el enlace entrante (LLRB 2-3) y las
  # reparaciones construyen nodos nuevos en vez de mutar los compartidos.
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

    # Constructor completo del patron persistente Node(key, count, color, left, right).
    def initialize(@key : Int32, @count : Int32, @color : Color,
                   @left : RedBlackNode?, @right : RedBlackNode?)
    end
  end

  class RedBlackTree
    # La raiz es propiedad publica: rb_insert es una funcion de modulo y
    # Crystal no tiene friend como C++, asi que necesita escribirla.
    property root : RedBlackNode?

    def initialize
      @root = nil
    end
  end

  # Hoare con pivote central: devuelve una frontera low <= j < high, no la
  # posicion final del pivote. Los topes i < high y j > low son los del
  # pseudocodigo y evitan que i o j se salgan del rango.
  private def self.partition(arr : Array(Int32), low : Int32, high : Int32) : Int32
    pivot = arr[low + (high - low) // 2]
    i = low
    j = high
    loop do
      while i < high && arr[i] < pivot
        i += 1
      end
      while j > low && arr[j] > pivot
        j -= 1
      end
      return j if i >= j
      arr[i], arr[j] = arr[j], arr[i]
      i += 1
      j -= 1
    end
  end

  # Recursion sobre el lado menor y bucle sobre el mayor: profundidad O(log n).
  private def self.quick_help(arr : Array(Int32), low : Int32, high : Int32)
    while low < high
      p = partition(arr, low, high)
      if p - low < high - p - 1
        quick_help(arr, low, p)
        low = p + 1
      else
        quick_help(arr, p + 1, high)
        high = p
      end
    end
  end

  def self.quick_sort(arr : Array(Int32)?) : Array(Int32)?
    return arr if arr.nil?
    quick_help(arr, 0, arr.size - 1)
    arr
  end

  private def self.merge_runs(arr : Array(Int32), buf : Array(Int32), low : Int32, mid : Int32, high : Int32)
    i, j, k = low, mid + 1, low
    while i <= mid && j <= high
      if arr[i] <= arr[j]
        buf[k] = arr[i]
        i += 1
      else
        buf[k] = arr[j]
        j += 1
      end
      k += 1
    end
    while i <= mid
      buf[k] = arr[i]
      i += 1
      k += 1
    end
    while j <= high
      buf[k] = arr[j]
      j += 1
      k += 1
    end
    (low..high).each do |l|
      arr[l] = buf[l]
    end
  end

  private def self.merge_help(arr : Array(Int32), buf : Array(Int32), low : Int32, high : Int32)
    if low < high
      mid = low + (high - low) // 2
      merge_help(arr, buf, low, mid)
      merge_help(arr, buf, mid + 1, high)
      merge_runs(arr, buf, low, mid, high)
    end
  end

  # El resultado es otro arreglo: la entrada no se modifica.
  def self.merge_sort(arr : Array(Int32)?) : Array(Int32)?
    return nil if arr.nil?
    result = arr.dup
    buf = Array(Int32).new(result.size, 0)
    merge_help(result, buf, 0, result.size - 1)
    result
  end

  # sift_down(arr, n, root): mientras root < div(n, 2) el nodo baja por el hijo
  # mayor. En Crystal un indice negativo es valido (cuenta desde el final), asi
  # que la guarda de root es obligatoria.
  private def self.sift_down_impl(arr : Array(Int32), n : Int32, root : Int32)
    return if root < 0 || root >= n
    cur = root
    loop do
      left = 2 * cur + 1
      return if left >= n
      largest = left
      right = left + 1
      if right < n && arr[right] > arr[largest]
        largest = right
      end
      return if arr[cur] >= arr[largest]
      arr[cur], arr[largest] = arr[largest], arr[cur]
      cur = largest
    end
  end

  # Construccion bottom-up: para i = div(n, 2) - 1 hasta 0, sift_down(arr, n, i).
  def self.heap_build(arr : Array(Int32)) : Array(Int32)?
    n = arr.size
    return arr if n <= 1
    i = n // 2
    while i > 0
      i -= 1
      sift_down_impl(arr, n, i)
    end
    arr
  end

  def self.sift_down(arr : Array(Int32), n : Int32, root : Int32) : Array(Int32)?
    return nil if n <= 0 || n > arr.size || root < 0 || root >= n
    sift_down_impl(arr, n, root)
    arr
  end

  def self.heap_sort(arr : Array(Int32)?) : Array(Int32)?
    return nil if arr.nil?
    n = arr.size
    return arr if n <= 1
    heap_build(arr)
    (n - 1).downto(1) do |end_index|
      arr[0], arr[end_index] = arr[end_index], arr[0]
      sift_down_impl(arr, end_index, 0)
    end
    arr
  end

  # --- Arbol rojo-negro LLRB 2-3 -------------------------------------------
  # Insercion recursiva y sin punteros al padre. Cada reparacion devuelve una
  # raiz nueva, asi que el arbol anterior no se muta ni comparte estructura.

  # is_red(node): NIL es falso y no se lee ningun campo de NIL.
  private def self.is_red(node : RedBlackNode?) : Bool
    !node.nil? && node.not_nil!.color.red?
  end

  private def self.opposite(color : Color) : Color
    color.red? ? Color::Black : Color::Red
  end

  # llrb_rotate_left(node): child = node.right; node.right = child.left;
  # child.left = node; child.color = node.color; node.color = rojo.
  private def self.rotate_left(node : RedBlackNode) : RedBlackNode
    child = node.right.not_nil!
    RedBlackNode.new(
      child.key,
      child.count,
      node.color,
      RedBlackNode.new(node.key, node.count, Color::Red, node.left, child.left),
      child.right
    )
  end

  # llrb_rotate_right(node): espejo de la rotacion izquierda.
  private def self.rotate_right(node : RedBlackNode) : RedBlackNode
    child = node.left.not_nil!
    RedBlackNode.new(
      child.key,
      child.count,
      node.color,
      child.left,
      RedBlackNode.new(node.key, node.count, Color::Red, child.right, node.right)
    )
  end

  # llrb_flip_colors(node): el nodo y sus dos hijos alternan color; la insercion
  # garantiza que ambos hijos existen y son rojos.
  private def self.flip_colors(node : RedBlackNode) : RedBlackNode
    left = node.left.not_nil!
    right = node.right.not_nil!
    RedBlackNode.new(
      node.key,
      node.count,
      opposite(node.color),
      RedBlackNode.new(left.key, left.count, opposite(left.color), left.left, left.right),
      RedBlackNode.new(right.key, right.count, opposite(right.color), right.left, right.right)
    )
  end

  # llrb_insert(node, key): un duplicado solo incrementa count y las tres reglas
  # se aplican en orden, porque una rotacion puede exponer la siguiente. La
  # raiz devuelta puede ser roja: la insercion completa la pinta de negro.
  private def self.llrb_insert(node : RedBlackNode?, key : Int32) : RedBlackNode
    return RedBlackNode.new(key) if node.nil?
    n = node.not_nil!
    n = if key < n.key
          RedBlackNode.new(n.key, n.count, n.color, llrb_insert(n.left, key), n.right)
        elsif key > n.key
          RedBlackNode.new(n.key, n.count, n.color, n.left, llrb_insert(n.right, key))
        else
          RedBlackNode.new(n.key, n.count + 1, n.color, n.left, n.right)
        end
    n = rotate_left(n) if is_red(n.right) && !is_red(n.left)
    left = n.left
    n = rotate_right(n) if is_red(left) && is_red(left.not_nil!.left)
    n = flip_colors(n) if is_red(n.left) && is_red(n.right)
    n
  end

  def self.rb_empty : RedBlackTree
    RedBlackTree.new
  end

  # Insercion completa: ennegrece la raiz devuelta por llrb_insert.
  def self.rb_insert(tree : RedBlackTree, key : Int32) : RedBlackNode
    inserted = llrb_insert(tree.root, key)
    root = RedBlackNode.new(inserted.key, inserted.count, Color::Black,
      inserted.left, inserted.right)
    tree.root = root
    root
  end

  # append_in_order(node, result): emision in-order con las repeticiones de count.
  private def self.append_in_order(node : RedBlackNode?, arr : Array(Int32))
    return if node.nil?
    n = node.not_nil!
    append_in_order(n.left, arr)
    n.count.times { arr << n.key }
    append_in_order(n.right, arr)
  end

  def self.rb_to_sequence(tree : RedBlackTree) : Array(Int32)
    result = [] of Int32
    append_in_order(tree.root, result)
    result
  end

  def self.red_black_tree_sort(arr : Array(Int32)?) : Array(Int32)?
    return nil if arr.nil?
    tree = rb_empty
    arr.each do |value|
      rb_insert(tree, value)
    end
    rb_to_sequence(tree)
  end
end
