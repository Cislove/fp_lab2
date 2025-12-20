defmodule FpLab2 do
  alias HashmapMultiset, as: HMS
  def run do
    ms = HMS.new()
    ms = Multiset.add(ms, 1)
    ms = Multiset.add(ms, 1)
    IO.puts(Multiset.count(ms, 1))
  end
end
