defmodule HashmapMultiset do
  @moduledoc """
  Реализация multiset на openAddressHashMap
  """

  defstruct map: nil

  @type t :: %__MODULE__{
          map: OpenAddressHashmap.t()
        }

  def new do
    %HashmapMultiset{map: OpenAddressHashmap.new()}
  end
end

defimpl Monoid, for: HashmapMultiset do
  def combine(
        %HashmapMultiset{map: map1},
        %HashmapMultiset{map: map2}
      ) do
    new_map =
      OpenAddressHashmap.reduce(map1, OpenAddressHashmap.new(), fn {key, value}, acc ->
        OpenAddressHashmap.put(acc, key, value)
      end)

    new_map =
      OpenAddressHashmap.reduce(map2, new_map, fn {key, value}, acc ->
        current =
          case OpenAddressHashmap.get(acc, key) do
            :NOT_FOUND -> 0
            n -> n
          end

        OpenAddressHashmap.put(acc, key, current + value)
      end)

    %HashmapMultiset{map: new_map}
  end

  def empty(%HashmapMultiset{} = _ms) do
    %HashmapMultiset{map: OpenAddressHashmap.new()}
  end
end

defimpl Multiset, for: HashmapMultiset do
  alias OpenAddressHashmap, as: Hashmap

  def add(%HashmapMultiset{map: map} = ms, elem) do
    new_map = Hashmap.put(map, elem, count(ms, elem) + 1)
    %HashmapMultiset{ms | map: new_map}
  end

  def remove(%HashmapMultiset{map: map} = ms, elem) do
    case count(ms, elem) do
      0 -> :NOT_FOUND
      _ -> %HashmapMultiset{ms | map: Hashmap.put(map, elem, count(ms, elem) - 1)}
    end
  end

  def count(%HashmapMultiset{map: map}, elem) do
    case Hashmap.get(map, elem) do
      :NOT_FOUND -> 0
      n -> n
    end
  end

  def filter(%HashmapMultiset{map: map}, compare_function) do
    new_map =
      Hashmap.reduce(map, Hashmap.new(), fn {k, v}, acc ->
        if compare_function.({k, v}), do: Hashmap.put(acc, k, v), else: acc
      end)

    %HashmapMultiset{map: new_map}
  end

  def map(%HashmapMultiset{map: map}, fun) do
    new_map =
      Hashmap.reduce(map, Hashmap.new(), fn {value, count}, acc ->
        new_value = fun.(value)

        case Hashmap.get(acc, new_value) do
          :NOT_FOUND -> Hashmap.put(acc, new_value, count)
          x -> Hashmap.put(acc, new_value, count + x)
        end
      end)

    %HashmapMultiset{map: new_map}
  end

  def foldl(%HashmapMultiset{map: map}, acc, fun) do
    Hashmap.reduce(map, acc, fun)
  end

  def foldr(%HashmapMultiset{map: map}, acc, fun) do
    Hashmap.reduce_right(map, acc, fun)
  end

  def size(%HashmapMultiset{map: map}) do
    foldl(%HashmapMultiset{map: map}, 0, fn {_key, count}, acc ->
      acc + count
    end)
  end

  def member?(%HashmapMultiset{map: map}, elem) do
    Hashmap.get(map, elem) != :NOT_FOUND
  end

  def equals?(
        %HashmapMultiset{map: map1},
        %HashmapMultiset{map: map2}
      ) do
    with :ok <- all_elements_equals?(map1, map2),
         :ok <- all_elements_equals?(map2, map1) do
      true
    else
      _ -> false
    end
  end

  defp all_elements_equals?(%OpenAddressHashmap{} = from_map, %OpenAddressHashmap{} = to_map) do
    Hashmap.reduce(from_map, :ok, fn {k, v}, acc ->
      if acc == :error do
        :error
      else
        case Hashmap.get(to_map, k) do
          ^v -> :ok
          _ -> :error
        end
      end
    end)
  end
end
