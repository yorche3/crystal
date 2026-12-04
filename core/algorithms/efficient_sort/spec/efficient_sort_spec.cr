require "./spec_helper"

private def assert_expected(case_name : String, actual : A, expected : E) forall A, E
  actual.should eq(expected), "#{case_name} should return #{expected}"
end

private alias SortFn = Proc(Array(Int32)?, Array(Int32)?)

private SORTERS = {
  "quick_sort"          => ->(a : Array(Int32)?) { EfficientSort.quick_sort(a) },
  "merge_sort"          => ->(a : Array(Int32)?) { EfficientSort.merge_sort(a) },
  "heap_sort"           => ->(a : Array(Int32)?) { EfficientSort.heap_sort(a) },
  "red_black_tree_sort" => ->(a : Array(Int32)?) { EfficientSort.red_black_tree_sort(a) },
}
private IN_PLACE = ["quick_sort", "heap_sort"]

private SORT_CASES = [
  {"unordered sequence", [[12, 11, 13, 5, 6, 7]], [[5, 6, 7, 11, 12, 13]]},
  {"sequence with duplicates", [[4, 10, 3, 5, 1, 4]], [[1, 3, 4, 4, 5, 10]]},
  {"all equal", [[5, 5, 5]], [[5, 5, 5]]},
  {"ascending", [[1, 2, 3, 4, 5]], [[1, 2, 3, 4, 5]]},
  {"reverse-ordered sequence", [[9, 8, 7, 6, 5, 4]], [[4, 5, 6, 7, 8, 9]]},
  {"odd and even sized sequences", [[3, 1, 2], [4, 2, 1, 3]], [[1, 2, 3], [1, 2, 3, 4]]},
  {"sequence with negatives", [[0, -5, 7, -2, 3]], [[-5, -2, 0, 3, 7]]},
  {"two elements", [[2, 1], [1, 2], [1, 1]], [[1, 2], [1, 2], [1, 1]]},
  {"repeated negatives", [[-1, 0, -1]], [[-1, -1, 0]]},
  {"single element and empty", [[1], [] of Int32], [[1], [] of Int32]},
]

private def frequencies(arr : Array(Int32)) : Hash(Int32, Int32)
  arr.tally.transform_values(&.to_i32)
end

private def check_heap(case_name : String, arr : Array(Int32), n : Int32)
  (0...n).each do |i|
    [2 * i + 1, 2 * i + 2].each do |child|
      next if child >= n
      (arr[i] >= arr[child]).should be_true, "#{case_name} should keep parent >= children at #{i}"
    end
  end
end

private def check_node(case_name : String, node : EfficientSort::RedBlackNode?, low : Int32?, high : Int32?) : {Int32, Int32}
  return {1, 0} if node.nil?
  key = node.key
  # Cada clave es unica (los duplicados comparten nodo via count), asi que las
  # cotas de los ancestros se comparan en estricto: un hijo con la misma clave
  # del padre seria un error.
  (low.nil? || key > low).should be_true, "#{case_name} should respect strict lower ancestor bound"
  (high.nil? || key < high).should be_true, "#{case_name} should respect strict upper ancestor bound"
  (node.count > 0).should be_true, "#{case_name} should keep positive counts"
  if node.color.red?
    [node.left, node.right].each do |child|
      (child.nil? || child.color.black?).should be_true, "#{case_name} should have no red-red links"
    end
  end
  (node.right.nil? || node.right.not_nil!.color.black?).should be_true, "#{case_name} should have no red right links"
  left_black, left_count = check_node(case_name, node.left, low, key)
  right_black, right_count = check_node(case_name, node.right, key, high)
  left_black.should eq(right_black), "#{case_name} should have equal black height"
  {left_black + (node.color.black? ? 1 : 0), left_count + right_count + node.count}
end

private def check_tree(case_name : String, tree : EfficientSort::RedBlackTree, inserted : Int32)
  root = tree.root
  return if root.nil? && inserted == 0
  root.should_not be_nil, "#{case_name} should have a root"
  (root.not_nil!.color.black?).should be_true, "#{case_name} should have a black root"
  _, total = check_node(case_name, root, nil, nil)
  total.should eq(inserted), "#{case_name} should have counts summing to insertions"
end

describe EfficientSort do
  SORTERS.each do |sorter_name, sorter|
    describe sorter_name do
      SORT_CASES.each do |case_name, inputs, outputs|
        it "sorts #{case_name}" do
          inputs.each_with_index do |standard_input, index|
            standard_output = outputs[index]
            input = standard_input.dup
            actual = sorter.call(input)
            assert_expected("#{sorter_name} #{case_name} result", actual, standard_output)
            if IN_PLACE.includes?(sorter_name)
              actual.not_nil!.same?(input).should be_true, "#{sorter_name} #{case_name} should keep container identity"
            else
              actual.not_nil!.same?(input).should be_false, "#{sorter_name} #{case_name} should return another container"
              assert_expected("#{sorter_name} #{case_name} input", input, standard_input)
            end
            assert_expected("#{sorter_name} #{case_name} frequencies", frequencies(actual.not_nil!), frequencies(standard_input))
          end
        end
      end

      it "keeps absent input distinct from [], [0] and [-1]" do
        assert_expected("#{sorter_name} absent input", sorter.call(nil), nil)
        assert_expected("#{sorter_name} empty input", sorter.call([] of Int32), [] of Int32)
        assert_expected("#{sorter_name} zero input", sorter.call([0]), [0])
        assert_expected("#{sorter_name} minus one input", sorter.call([-1]), [-1])
      end
    end
  end

  describe "heap invariants" do
    [[] of Int32, [1], [12, 11, 13, 5, 6, 7], [3, 1, 2], [4, 2, 1, 3], [9, 8, 7, 6, 5, 4, 3], [4, 10, 3, 5, 1, 4]].each do |standard_input|
      it "holds after build and each extraction for #{standard_input}" do
        n = standard_input.size
        heap = EfficientSort.heap_build(standard_input.dup)
        heap.should_not be_nil, "heap_build #{standard_input} should return an array"
        heap = heap.not_nil!
        assert_expected("heap_build #{standard_input} frequencies", frequencies(heap), frequencies(standard_input))
        check_heap("heap_build #{standard_input}", heap, n)
        active = n
        while active > 1
          heap[0], heap[active - 1] = heap[active - 1], heap[0]
          active -= 1
          stepped = EfficientSort.sift_down(heap, active, 0)
          stepped.should_not be_nil, "sift_down #{standard_input} should return an array"
          heap = stepped.not_nil!
          check_heap("extraction #{standard_input} active=#{active}", heap, active)
          sorted_suffix = heap[active..]
          assert_expected("extraction #{standard_input} sorted suffix", sorted_suffix, sorted_suffix.sort)
          (heap[0...active].max <= sorted_suffix.min).should be_true, "extraction #{standard_input} should keep prefix <= suffix"
        end
        assert_expected("extraction #{standard_input} final order", heap, standard_input.sort)
      end
    end
  end

  describe "heap steps reject invalid arguments" do
    it "returns nil and leaves the sequence untouched" do
      arr = [3, 1, 2]
      snapshot = arr.dup
      EfficientSort.sift_down(arr, 0, 0).should be_nil
      arr.should eq snapshot
      EfficientSort.sift_down(arr, 4, 0).should be_nil
      arr.should eq snapshot
      EfficientSort.sift_down(arr, 3, 3).should be_nil
      EfficientSort.sift_down(arr, 3, -1).should be_nil
      EfficientSort.sift_down(arr, -1, 0).should be_nil
      arr.should eq snapshot
    end
  end

  describe "red-black invariants after each insertion" do
    [
      {"left rotation", [1, 2]},
      {"right rotation and colors", [3, 2, 1]},
      {"combined rotations", [3, 1, 2]},
      {"propagation", [1, 2, 3, 4, 5, 6, 7]},
      {"reverse propagation", [7, 6, 5, 4, 3, 2, 1]},
      {"counts", [2, 2, 1, 3, 2]},
    ].each do |case_name, standard_input|
      it "holds for #{case_name}" do
        tree = EfficientSort.rb_empty
        standard_input.each_with_index do |value, index|
          EfficientSort.rb_insert(tree, value)
          check_tree("#{case_name} after inserting #{value}", tree, index + 1)
        end
        assert_expected("#{case_name} in-order", EfficientSort.rb_to_sequence(tree), standard_input.sort)
      end
    end

    it "starts empty" do
      tree = EfficientSort.rb_empty
      assert_expected("empty tree root", tree.root, nil)
      assert_expected("empty tree sequence", EfficientSort.rb_to_sequence(tree), [] of Int32)
    end
  end
end
