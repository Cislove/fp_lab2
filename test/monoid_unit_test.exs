defmodule MonoidUnitTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias HashmapMultiset
  alias Monoid
  alias Multiset

  def multiset_generator do
    StreamData.list_of(StreamData.term(), min_length: 0, max_length: 10)
    |> StreamData.map(fn elements ->
      Enum.reduce(elements, HashmapMultiset.new(), fn elem, ms ->
        Multiset.add(ms, elem)
      end)
    end)
  end

  describe "Проверка на то, что структура моноид" do
    property "нейтральный элемент работает при левом объединении" do
      check all ms <- multiset_generator() do
        empty = Monoid.empty(ms)
        result = Monoid.combine(empty, ms)
        assert multiset_equal?(result, ms)
      end
    end

    property "нейтральный элемент работает при правом объединении" do
      check all ms <- multiset_generator() do
        empty = Monoid.empty(ms)
        result = Monoid.combine(ms, empty)
        assert multiset_equal?(result, ms)
      end
    end

    property "проверка ассоциативности" do
      check all ms1 <- multiset_generator(),
                ms2 <- multiset_generator(),
                ms3 <- multiset_generator() do
        left = Monoid.combine(Monoid.combine(ms1, ms2), ms3)
        right = Monoid.combine(ms1, Monoid.combine(ms2, ms3))
        assert multiset_equal?(left, right)
      end
    end
  end

  defp multiset_equal?(ms1, ms2) do
    items1 = OpenAddressHashmap.items(ms1.map) |> Enum.sort()
    items2 = OpenAddressHashmap.items(ms2.map) |> Enum.sort()
    items1 == items2
  end
end
