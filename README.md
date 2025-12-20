# Лабораторная работа №1
**Выполнил**: Рахимов Ильнар (409442)
***
## Вариант 
![alt text](image.png)
Реализовать Multiset на OpenAddress Hashmap
## Требования
1. Функции:
 - добавление и удаление элементов;
 - фильтрация;
 - отображение (map);
 - свертки (левая и правая);
 - структура должна быть моноидом.
2. Структуры данных должны быть неизменяемыми.
Библиотека должна быть протестирована в рамках unit testing.
3. Библиотека должна быть протестирована в рамках property-based тестирования (как минимум 3 свойства, включая свойства моноида).
4. Структура должна быть полиморфной.
5. Требуется использовать идиоматичный для технологии стиль программирования. Примечание: некоторые языки позволяют получить большую часть API через реализацию небольшого интерфейса. Так как лабораторная работа про ФП, а не про экосистему языка -- необходимо реализовать их вручную и по возможности -- обеспечить совместимость.
6. Обратите внимание:
 - API должно быть реализовано для заданного интерфейса и оно не должно "протекать". На уровне тестов -- в первую очередь нужно протестировать именно API (dict, set, bag).
 - Должна быть эффективная реализация функции сравнения (не наивное приведение к спискам, их сортировка с последующим сравнением), реализованная на уровне API, а не внутреннего представления.
***
## Ключевые элементы реализации
### Общая струкура
1. OpenAddressHashmap - словарь с открытой адресацией(все элементы хранятся в непрерывном массиве)
2. Multiset - протокол, описывающий функции Multiset
3. Monoid - протокол, описывающий поведение структуры как моноида 
### Добавление, получение и удаление элементов:
```elixir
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
```
### Фильтрация
```elixir
  def filter(%HashmapMultiset{map: map}, compare_function) do
    new_map =
      Hashmap.reduce(map, Hashmap.new(), fn {k, v}, acc ->
        if compare_function.({k, v}), do: Hashmap.put(acc, k, v), else: acc
      end)

    %HashmapMultiset{map: new_map}
  end
```
### Отображение (map):
```elixir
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
```
### Свертки (левая и правая):
```elixir
  def foldl(%HashmapMultiset{map: map}, acc, fun) do
    Hashmap.reduce(map, acc, fun)
  end

  def foldr(%HashmapMultiset{map: map}, acc, fun) do
    Hashmap.reduce_right(map, acc, fun)
  end
```
### Соответствие свойсту моноида
```elixir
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
```

## Тестирование 
В рамках данной работы были применены два инструмента:
* ExUnit - для модульного тестирования;
* StreamData - для тестирования свойств (property-based).

## Вывод
В ходе работы реализовано полиморфное изменяемое множество на основе хэш-мапы на массиве: вставка/удаление, фильтрация, отображение, свёртки, свойства моноида. Через unit‑ и property‑based тесты проверены корректность базовых операций, эквивалентность множеств и законы моноида. Elixir продемонстрировал возможность простого создания различных структур данных с использованием полиморфизма
