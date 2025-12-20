defmodule MultisetUnitTest do
  use ExUnit.Case, async: true

  alias HashmapMultiset

  describe "new/0" do
    test "Создание пустого мультисета" do
      ms = HashmapMultiset.new()
      assert Multiset.count(ms, :any) == 0
    end
  end

  describe "add/2" do
    test "Добавление в мультисет" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      assert Multiset.count(ms, "apple") == 1
    end

    test "Добавление нескольких элементов" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "apple")
      assert Multiset.count(ms, "apple") == 3
    end

    test "Добавление разных элементов" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "banana")
      assert Multiset.count(ms, "apple") == 1
      assert Multiset.count(ms, "banana") == 1
      assert Multiset.count(ms, "cherry") == 0
    end
  end

  describe "remove/2" do
    test "Проверка уменьшения количества элементов" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "apple")
      ms = Multiset.remove(ms, "apple")
      assert Multiset.count(ms, "apple") == 1
    end

    test "Проверка полного удаления элементов" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      ms = Multiset.remove(ms, "apple")
      assert Multiset.count(ms, "apple") == 0
    end

    test "Удаление несуществующего элемента" do
      ms = HashmapMultiset.new()
      assert Multiset.remove(ms, "apple") == :NOT_FOUND
    end
  end

  describe "count/2" do
    test "0 для несуществующего" do
      ms = HashmapMultiset.new()
      assert Multiset.count(ms, "apple") == 0
    end

    test "Корректно для существующих" do
      ms = HashmapMultiset.new()
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "apple")
      ms = Multiset.add(ms, "banana")
      ms = Multiset.remove(ms, "apple")
      assert Multiset.count(ms, "apple") == 1
      assert Multiset.count(ms, "banana") == 1
    end
  end

end
