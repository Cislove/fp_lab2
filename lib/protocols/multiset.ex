defprotocol Multiset do
  @doc "Добавить элемент в множество"
  def add(set, elem)

  @doc "Удалить элемент"
  def remove(set, elem)

  @doc "количество элементов"
  def count(set, elem)

  @doc "Фильтрация элементов, оставляет только те, для которых pred == true"
  def filter(set, pred)

  @doc "Отображение элементов (map)"
  def map(set, fun)

  @doc "Левая свертка по всем копиям элементов"
  def foldl(set, acc, fun)

  @doc "Правая свертка по всем копиям элементов"
  def foldr(set, acc, fun)

  # @doc "Моноидное объединение: сумма кратностей"
  # def combine(a, b)

  # @doc "Пустое мультимножество того же типа (нейтральный элемент моноида)"
  # def empty(set)

  @doc "Количество всех копий (сумма кратностей)"
  def size(set)

  @doc "Есть ли хотя бы одна копия elem"
  def member?(set, elem)

  @doc "Структурное сравнение (O(n)); эквивалентность мультимножеств"
  def equals?(a, b)
end
