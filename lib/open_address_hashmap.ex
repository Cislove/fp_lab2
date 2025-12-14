defmodule OpenAddressHashmap do
  @moduledoc """
  Хеш-таблица с открытой адресацией, характеристики:
  - линейное пробирование с шагом == 1
  - пороговой коэффициент загрузки таблицы при преодолении которого
    происходит уввелечение таблицы == 0.7
  - размер по умочанию == 8 и должен быть степенью двойки
  """

  @resise_coef 0.7
  @probing_step 1
  @initial_size 8

  @type bucket :: {:entry, any(), any()} | :deleted | :empty

  defstruct capacity: @initial_size,
            size: 0,
            number_of_deleted: 0,
            buckets: Tuple.duplicate(:empty, @initial_size)

  @type t :: %OpenAddressHashmap{
    capacity: pos_integer(),
    size: non_neg_integer(),
    number_of_deleted: non_neg_integer(),
    buckets: tuple()
  }

  @spec new(pos_integer()) :: OpenAddressHashmap.t()
  def new(capacity \\ @initial_size)
          when is_integer(capacity) and
          capacity > 0 do
    capacity = next_pow2(max(capacity, @initial_size))
    %OpenAddressHashmap{capacity: capacity, buckets: Tuple.duplicate(:empty, capacity)}
  end

  @spec put(OpenAddressHashmap.t(), any(), any()) :: OpenAddressHashmap.t()
  def put(map, key, value) do
    case find_key_index(map, hash(map, key), value) do
      index ->
        map.buckets[index] = {:entry, key, value}
        map.size = map_size + 1

      {:entry, index} -> map.buckets[index] = {:entry, key, value}

      {:old_bucket, index} -> map.bucket[index] = {:entry, key, value}
    end
  end

  @spec get(OpenAddressHashmap.t(), any()) :: any()
  def get(map, key) do
    find_key_value(map, hash(map, key), key)
  end


  defp find_key_value(map, index, key) do
    case map.buckets[index] do
      {:entry, key, value} ->
        value

      {:entry, not_key} ->
        find_key_value(map, next_probation_index(index), key)

      {:empty} ->
        :NOT_FOUND

    end
  end

  defp find_key_index(map, index, value, acc) do
    if acc == :nil, do: :map_is_crowded, else: acc
  end

  defp find_key_index(map, index, value, acc) when index < capacity do
    case map.buckets[index] do
      {:entry, key, value} ->
        {:entry, index}

      {:entry, key, not_value} ->
        find_key_index(map, next_probation_index(next), value, acc)

      {:empty} ->
        index

      {:deleted} ->
        if acc == :nil, do: acc = index
        find_key_index(map, next_probation_index(next), value, acc)
    end
  end


  defp next_probation_index(index), do: index + @probing_step

  @spec hash(OpenAddressHashmap.t(), any()) :: any()
  defp hash(map, key), do: :erlang.phash2(key, map.capacity)

  defp next_pow2(n) when n > 0 do
    Stream.iterate(1, &(&1 * 2))
    |> Enum.find(&(&1 >= n))
  end
end
