defmodule HashmapMultiset do
  @moduledoc """
  Реализация multiset на openAddressHashMap
  """

  alias OpenAddressHashmap, as: Hashmap

  defstruct map: Hashmap.new()

  defimpl MultisetProtocol do
    def add(%HashmapMultiset{map: map} = ms, elem) do
      new_map = Hashmap.put(map, elem, count(ms, elem) + 1)
      %HashmapMultiset{ms | map: new_map}
    end

    #TODO: добавить удаление элемента из мапы
    def remove(%HashmapMultiset{map: map} = ms, elem) do
      count = count(ms, elem)
      case count(ms, elem) do
        0 -> :NOT_FOUND
        n -> Hashmap.put(map, elem, count(ms, elem) - 1)
      end
    end


    def count(%HashmapMultiset{map: map}, elem) do
      count = case Hashmap.get(map, elem) do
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
      new_map = Hashmap.items()
        |> Enum.reduce(Hashmap.new(), fn {value, count}, acc ->
          new_value = fun.(value)
          case Hashmap.get(acc, new_value) do
            :NOT_FOUND -> Hashmap.put(acc, new_value, count)

            x -> Hashmap.put(acc, new_value, count + x)
          end
        end)

      %HashmapMultiset{map: new_map}
    end

    def foldl(set, acc, fun) do

    end



    def size(%HashmapMultiset{map: map}) do
      Hashmap.items(map)
      |> Enum.count()
    end

    def member?(%HashmapMultiset{map: map}, elem) do
      Hashmap.get(map, elem) != :NOT_FOUND
    end

    def equals?(
      %HashmapMultiset{map: map1} = ms1,
      %HashmapMultiset{map: map2} = ms2) do

      with :ok <- allElementsEquals?(Hashmap.items(map1), map2),
           :ok <- allElementsEquals?(Hashmap.items(map2), map1) do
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

  defimpl MonoidProtocol do
    def combine(%HashmapMultiset{map: map1} = ms1,
                %HashmapMultiset{map: map2} = ms2) do

      new_ms = empty(ms1)

      Hashmap.items()
      |> Enum.each(fn {k, v} ->
        Hashmap.put(new_ms, k, v)
      end)
    end

    def empty(%HashmapMultiset{map: map} = ms) do
        struct(ms)
    end
  end

  def new(), do: %__MODULE__{}

end
