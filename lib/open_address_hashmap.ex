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
    resize_if_needed(map)
    case find_key_index(map, hash(map, key), value) do
      {:entry, index} ->
        new_buckets = put_elem(map.buckets, index, {:entry, key, value})
        %OpenAddressHashmap{map | buckets: new_buckets, size: map.size + 1}

      index ->
        new_buckets = put_elem(map.buckets, index, {:entry, key, value})
        %OpenAddressHashmap{map | buckets: new_buckets, number_of_deleted: map.number_of_deleted - 1, size: map.size + 1}

    end

  end

  @spec get(OpenAddressHashmap.t(), any()) :: any()
  def get(map, key) do
    find_key_value(map, hash(map, key), key)
  end

  @spec update(OpenAddressHashmap.t(), any(), (any() -> :ok)) :: :ok | :error
  def update(%OpenAddressHashmap{} = map, key, fun) do
    resize_if_needed(map)
    do_update(map, key, fun, hash(map, key))
  end

  defp do_update(map, key, fun, index) when index < capacity do
    case map.buckets[index] do
      {:entry, key, value} ->
        new_value = fun.(value)
        new_buckets = put_elem(map.buckets, index, {:entry, key, new_value})
        %OpenAddressHashmap{map | buckets: new_buckets}

      {:entry, _, _} -> do_update(map, key, fun, next_probation_index(index))

      :empty -> :error

      :deleted -> do_update(map, key, fun, next_probation_index(index))
    end
  end

  defp do_update(_map, _key, _fun, _index), do: :error


  @spec items(OpenAddressHashmap.t()) :: list({any(), any()})
  def items(%OpenAddressHashmap{buckets: buckets}) do
      buckets
      |> Tuple.to_list()
      |> Enum.reduce([], fn
        {:entry, k, v}, acc -> [{k, v} | acc]

        _, acc -> acc
      end)
      |> Enum.reverse()
  end

  defp resize_if_needed(%OpenAddressHashmap{} = map) do
    if map.size + map.number_of_deleted >= @resise_coef * map.capacity do
      resize(map)
    end
  end


  defp find_key_value(map, index, key) when index < capacity do
    case map.buckets[index] do
      {:entry, key, value} ->
        value

      {:entry, ^key, _} ->
        find_key_value(map, next_probation_index(index), key)

      {:deleted} ->
        find_key_value(map, next_probation_index(index), key)

      {:empty} ->
        :NOT_FOUND

    end
  end

  defp find_key_value(_, _, _) do
    :NOT_FOUND
  end

  defp find_key_index(map, index, value, acc) when index < capacity do
    case map.buckets[index] do
      {:entry, key, _} -> {:entry, index}

      {:entry, _, _} ->
        find_key_index(map, next_probation_index(index), value, acc)

      :empty -> acc || index

      :deleted ->
        find_key_index(map, next_probation_index(index), value, acc || index)
    end
  end

  defp resize(map) do
    new_map = new(map.capacity * 2)
    items(map)
    |> Enum.each(fn {k, v} ->
      put(new_map, key, value)
    end)
  end


  defp next_probation_index(index), do: index + @probing_step

  @spec hash(OpenAddressHashmap.t(), any()) :: any()
  defp hash(map, key), do: :erlang.phash2(key, map.capacity)

  defp next_pow2(n) when n > 0 do
    Stream.iterate(1, &(&1 * 2))
    |> Enum.find(&(&1 >= n))
  end
end
