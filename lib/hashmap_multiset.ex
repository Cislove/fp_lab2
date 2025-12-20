defmodule HashmapMultiset do
  @moduledoc """
  Реализация multiset на openAddressHashMap
  """

  defstruct map: nil

  def new() do
    %HashmapMultiset{map: OpenAddressHashmap.new()}
  end

end

defimpl Monoid, for: HashmapMultiset do
  def combine(%HashmapMultiset{map: map1},
              %HashmapMultiset{map: map2}) do

    new_map = OpenAddressHashmap.items(map1)
    |> Enum.reduce(OpenAddressHashmap.new(), fn {key, value}, acc ->
      OpenAddressHashmap.put(acc, key, value)
    end)

    new_map = OpenAddressHashmap.items(map2)
    |> Enum.reduce(new_map, fn {key, value}, acc ->
      current = case OpenAddressHashmap.get(acc, key) do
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

  #TODO: Перенести логику в hashmap???
  def filter(%HashmapMultiset{map: map}, compare_function) do
    filtered = Hashmap.items(map)
    |> Enum.filter(compare_function)

    new_map = Enum.reduce(
      filtered,
      Hashmap.new(),
      fn {k, v}, acc ->
        Hashmap.put(acc, k, v)
      end)

    %HashmapMultiset{map: new_map}
  end

  def map(%HashmapMultiset{map: map}, fun) do
    new_map = Hashmap.items(map)
      |> Enum.reduce(Hashmap.new(), fn {value, count}, acc ->
        new_value = fun.(value)
        case Hashmap.get(acc, new_value) do
          :NOT_FOUND -> Hashmap.put(acc, new_value, count)

          x -> Hashmap.put(acc, new_value, count + x)
        end
      end)

    %HashmapMultiset{map: new_map}
  end

  @spec foldl(%HashmapMultiset{}, any(), (any(), any() -> any())) :: any()
  def foldl(%HashmapMultiset{map: map}, acc, fun) do
    map
    |> Hashmap.items()
    |> fold(acc, fun)
  end

  def foldr(%HashmapMultiset{map: map}, acc, fun) do
    map
    |> Hashmap.items()
    |> Enum.reverse()
    |> fold(acc, fun)
  end

  defp fold(enum, acc, fun) do
    Enum.reduce(enum, acc, fun)
  end

  def size(%HashmapMultiset{map: map}) do
    Hashmap.items(map)
    |> Enum.count()
  end

  def member?(%HashmapMultiset{map: map}, elem) do
    Hashmap.get(map, elem) != :NOT_FOUND
  end

  def equals?(
    %HashmapMultiset{map: map1},
    %HashmapMultiset{map: map2}) do

    with {:ok} <- allElementsEquals?(Hashmap.items(map1), map2),
         {:ok} <- allElementsEquals?(Hashmap.items(map2), map1) do
      true
    else
      _ -> false
    end
  end

  defp allElementsEquals?(list, map) do
    if Enum.all?(list, fn {k, v} ->
      Hashmap.get(map, k) == v
    end) do
      {:ok}
    else
      {:error}
    end
  end
end
