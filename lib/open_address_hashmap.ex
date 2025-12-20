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
            buckets: :array.new(@initial_size, default: :empty)

  @type t ::  %__MODULE__{
          capacity: pos_integer(),
          size: non_neg_integer(),
          number_of_deleted: non_neg_integer(),
          buckets: :array.array()
        }

  @spec new(pos_integer()) :: OpenAddressHashmap.t()
  def new(capacity \\ @initial_size)
      when is_integer(capacity) and
             capacity > 0 do
    capacity = next_pow2(max(capacity, @initial_size))
    %OpenAddressHashmap{capacity: capacity, buckets: :array.new(capacity, {:default, :empty})}
  end

  @spec put(OpenAddressHashmap.t(), any(), any()) :: OpenAddressHashmap.t()
  def put(map, key, value) do
    map = resize_if_needed(map)

    case find_key_index(map, hash(map, key), key, value, nil) do
      {nil, false} ->
        map = resize(map)
        find_key_index(map, hash(map, key), key, value, nil)

      {:entry, index} ->
        new_buckets = :array.set(index, {:entry, key, value}, map.buckets)
        %OpenAddressHashmap{map | buckets: new_buckets}

      {index, was_deleted} ->
        new_buckets = :array.set(index, {:entry, key, value}, map.buckets)
        deleted_dec = if was_deleted, do: -1, else: 0

        %OpenAddressHashmap{
          map
          | buckets: new_buckets,
            number_of_deleted: map.number_of_deleted + deleted_dec,
            size: map.size + 1
        }
    end
  end

  @spec get(OpenAddressHashmap.t(), any()) :: any()
  def get(map, key) do
    find_key_value(map, hash(map, key), key)
  end

  @spec update(OpenAddressHashmap.t(), any(), (any() -> any())) ::
          {:ok, OpenAddressHashmap.t()} | :error
  def update(%OpenAddressHashmap{} = map, key, fun) do
    map = resize_if_needed(map)
    do_update(map, key, fun, hash(map, key))
  end

  @spec items(OpenAddressHashmap.t()) :: list({any(), any()})
  def items(%OpenAddressHashmap{buckets: buckets}) do
    buckets
    |> :array.to_list()
    |> Enum.reduce([], fn
      {:entry, k, v}, acc -> [{k, v} | acc]
      _, acc -> acc
    end)
    |> Enum.reverse()
  end

  defp do_update(map, key, fun, index) when index < map.capacity do
    case :array.get(index, map.buckets) do
      {:entry, ^key, value} ->
        new_value = fun.(value)
        new_buckets = :array.set(index, {:entry, key, new_value}, map.buckets)
        {:ok, %OpenAddressHashmap{map | buckets: new_buckets}}

      {:entry, _, _} ->
        do_update(map, key, fun, next_probation_index(index, map.capacity))

      :empty ->
        :error

      :deleted ->
        do_update(map, key, fun, next_probation_index(index, map.capacity))
    end
  end

  defp do_update(_map, _key, _fun, _index), do: :error

  defp resize_if_needed(%OpenAddressHashmap{} = map) do
    if map.size + map.number_of_deleted >= @resise_coef * map.capacity do
      resize(map)
    else
      map
    end
  end

  defp find_key_value(map, index, key) when index < map.capacity do
    case :array.get(index, map.buckets) do
      {:entry, ^key, value} ->
        value

      {:entry, _, _} ->
        find_key_value(map, next_probation_index(index, map.capacity), key)

      :deleted ->
        find_key_value(map, next_probation_index(index, map.capacity), key)

      :empty ->
        :NOT_FOUND
    end
  end

  defp find_key_value(_, _, _) do
    :NOT_FOUND
  end

  defp find_key_index(map, index, key, value, acc) when index < map.capacity do
    case :array.get(index, map.buckets) do
      {:entry, ^key, _} ->
        {:entry, index}

      {:entry, _, _} ->
        find_key_index(map, next_probation_index(index, map.capacity), key, value, acc)

      :empty ->
        {acc || index, acc != nil}

      :deleted ->
        find_key_index(map, next_probation_index(index, map.capacity), key, value, acc || index)
    end
  end

  defp find_key_index(_, _, _, _, acc), do: {acc, acc != nil}

  defp resize(map) do
    new_map = new(map.capacity * 2)

    Enum.reduce(items(map), new_map, fn {key, value}, m ->
      put(m, key, value)
    end)
  end

  defp next_probation_index(index, capacity), do: rem(index + @probing_step, capacity)

  @spec hash(OpenAddressHashmap.t(), any()) :: any()
  defp hash(map, key), do: :erlang.phash2(key, map.capacity)

  defp next_pow2(n) when n > 0 do
    Stream.iterate(1, &(&1 * 2))
    |> Enum.find(&(&1 >= n))
  end

  @spec reduce(OpenAddressHashmap.t(), any(), (any(), any() -> any())) :: any()
  def reduce(%OpenAddressHashmap{buckets: buckets, capacity: capacity} = _map, acc, fun)
      when is_function(fun, 2) do
    do_reduce(buckets, 0, capacity, acc, fun)
  end

  defp do_reduce(_buckets, i, len, acc, _fun) when i >= len, do: acc

  defp do_reduce(buckets, i, len, acc, fun) do
    case :array.get(i, buckets) do
      {:entry, k, v} ->
        do_reduce(buckets, i + 1, len, fun.({k, v}, acc), fun)

      _ ->
        do_reduce(buckets, i + 1, len, acc, fun)
    end
  end

  @spec reduce_right(OpenAddressHashmap.t(), any(), (any(), any() -> any())) :: any()
  def reduce_right(%OpenAddressHashmap{buckets: buckets, capacity: capacity} = _map, acc, fun)
      when is_function(fun, 2) do
    do_reduce_right(buckets, capacity - 1, acc, fun)
  end

  defp do_reduce_right(_buckets, i, acc, _fun) when i < 0, do: acc

  defp do_reduce_right(buckets, i, acc, fun) do
    case :array.get(i, buckets) do
      {:entry, k, v} ->
        do_reduce_right(buckets, i - 1, fun.({k, v}, acc), fun)

      _ ->
        do_reduce_right(buckets, i - 1, acc, fun)
    end
  end
end
