defmodule OpenAddressHashmapTest do
  use ExUnit.Case, async: true

  alias OpenAddressHashmap

  describe "new/0" do
    test "Пустая мапа с дефолтной емкостью" do
      map = OpenAddressHashmap.new()
      assert map.capacity == 8
      assert map.size == 0
      assert map.number_of_deleted == 0
      assert OpenAddressHashmap.items(map) == []
    end
  end

  describe "new/1" do
    test "Пустая мапа с нестандартной емкостью" do
      map = OpenAddressHashmap.new(10)
      assert map.capacity == 16
      assert map.size == 0
    end
  end

  describe "put/3 and get/2" do
    test "Положить и достать элементы" do
      map = OpenAddressHashmap.new()
      map = OpenAddressHashmap.put(map, "key", "value")
      assert OpenAddressHashmap.get(map, "key") == "value"
      assert map.size == 1
    end

    test "Перезаписать существующий ключ-значение" do
      map = OpenAddressHashmap.new()
      map = OpenAddressHashmap.put(map, "key", "value1")
      map = OpenAddressHashmap.put(map, "key", "value2")
      assert OpenAddressHashmap.get(map, "key") == "value2"
      assert map.size == 1
    end

    test "Получить несуществующее ключ-значение" do
      map = OpenAddressHashmap.new()
      assert OpenAddressHashmap.get(map, "missing") == :NOT_FOUND
    end

    test "Несколько разных ключ-значение" do
      map = OpenAddressHashmap.new()
      map = OpenAddressHashmap.put(map, 1, "one")
      map = OpenAddressHashmap.put(map, 2, "two")
      map = OpenAddressHashmap.put(map, 3, "three")
      assert OpenAddressHashmap.get(map, 1) == "one"
      assert OpenAddressHashmap.get(map, 2) == "two"
      assert OpenAddressHashmap.get(map, 3) == "three"
      assert map.size == 3
    end
  end

  describe "update/3" do
    test "Обновить по существующему ключу" do
      map = OpenAddressHashmap.new()
      map = OpenAddressHashmap.put(map, "key", 10)
      assert {:ok, new_map} = OpenAddressHashmap.update(map, "key", &(&1 + 5))
      assert OpenAddressHashmap.get(new_map, "key") == 15
    end

    test "Обновить по несуществующему ключу" do
      map = OpenAddressHashmap.new()
      assert OpenAddressHashmap.update(map, "missing", &(&1 + 1)) == :error
    end
  end

  describe "items/1" do
    test "список ключ-значение" do
      map = OpenAddressHashmap.new()
      map = OpenAddressHashmap.put(map, 1, "a")
      map = OpenAddressHashmap.put(map, 2, "b")
      items = OpenAddressHashmap.items(map)
      assert length(items) == 2
      assert {1, "a"} in items
      assert {2, "b"} in items
    end

    test "список ключ-значение для пустой мапы" do
      map = OpenAddressHashmap.new()
      assert OpenAddressHashmap.items(map) == []
    end
  end

  describe "resize" do
    test "Увеличение размера внутреннего массива" do
      map = OpenAddressHashmap.new(8)
      initial_capacity = map.capacity
      map = Enum.reduce(1..7, map, fn i, m -> OpenAddressHashmap.put(m, i, i * 10) end)

      assert map.capacity > initial_capacity
      assert map.size == 7

      Enum.each(1..7, fn i ->
        assert OpenAddressHashmap.get(map, i) == i * 10
      end)
    end
  end

  describe "probation" do
    test "Проверка корректности работы пробации" do
      map = OpenAddressHashmap.new(8)
      map = Enum.reduce(1..20, map, fn i, m -> OpenAddressHashmap.put(m, i, i) end)

      assert map.size == 20
      assert map.capacity >= 32

      Enum.each(1..20, fn i ->
        assert OpenAddressHashmap.get(map, i) == i
      end)
    end
  end
end
