#!/usr/bin/env elixir

Code.require_file("lib/protocols/monoid.ex")
Code.require_file("lib/protocols/multiset.ex")
Code.require_file("lib/open_address_hashmap.ex")
Code.require_file("lib/hashmap_multiset.ex")

ms1 = HashmapMultiset.new()
ms2 = HashmapMultiset.new()

IO.inspect Monoid.combine(ms1, ms2)
