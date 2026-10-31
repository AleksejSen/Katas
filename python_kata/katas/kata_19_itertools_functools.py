# Kata: itertools & functools - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (itertools.batched)
#
# itertools: lazy building blocks for loops. functools: tools that work on
# functions.
#
# Key concepts:
# - count / cycle are infinite: limit them with islice
# - chain joins iterables, pairwise gives neighbours, batched gives chunks
# - groupby only groups NEIGHBOURS: sort by the same key first
# - accumulate gives running totals
# - permutations / combinations / product for combinatorics
# - reduce folds a list into one value, partial pre-fills arguments
#
# THEORY
#
# Iterator algebra
#   Every itertools function takes iterables and returns a lazy iterator.
#   They're written in C, so they're fast and use little memory, and they
#   compose like Unix pipes. Being iterators, the results are single-pass: wrap
#   them in list() to look at them twice.
#
# groupby works like Unix `uniq`
#   It starts a new group every time the key CHANGES, so equal keys must be
#   next to each other: sort by the same key first. The group iterators share
#   the underlying input; moving to the next group consumes the previous one,
#   so turn each group into a list right away (as the kata does).
#
# Combinatorics grow fast
#       permutations(n items, r)   n! / (n-r)!       order matters
#       combinations(n items, r)   n! / (r! (n-r)!)  order doesn't
#       product(n items, repeat=r) n ** r            every choice in every slot
#   20 items, all permutations: 2.4 * 10**18. Keep them lazy and stop early.
#
# reduce
#   reduce(f, [a, b, c], init) computes f(f(f(init, a), b), c). Without init it
#   fails on an empty input. sum, max, any, all, math.prod or a plain loop are
#   usually clearer, which is why Python 3 moved reduce out of the builtins.
#
# partial
#   partial(f, base=2) stores the arguments NOW and returns a callable. Unlike
#   a lambda it doesn't suffer from late binding (kata 06), it can be pickled
#   (handy for multiprocessing, kata 26), and its .func/.args/.keywords are
#   visible.
#
# More of functools
#   cache / lru_cache (kata 15), wraps (kata 15), total_ordering (kata 10),
#   cached_property (compute once per object), singledispatch (choose a
#   function by argument type, kata 23).
#
# operator module
#   operator.add, mul, itemgetter, attrgetter: the operators as C functions,
#   ready for reduce, map and key=.

import itertools as it
import operator
from functools import partial, reduce

print("=== itertools & functools Kata ===\n")
nums = [1, 2, 3, 4, 5, 6, 7, 8]

print(f"count(10, 5):  {list(it.islice(it.count(10, 5), 4))}")
print(f"cycle('ab'):   {list(it.islice(it.cycle('ab'), 5))}")
print(f"takewhile <4:  {list(it.takewhile(lambda n: n < 4, nums))}")

print(f"\nchain:         {list(it.chain([1, 2], 'ab'))}")
print(f"pairwise:      {list(it.pairwise([1, 4, 9, 16]))}")
print(f"batched(3):    {list(it.batched(nums, 3))}")
print(f"accumulate:    {list(it.accumulate(nums))}")

words = ["apple", "banana", "avocado", "blueberry", "cherry"]
first = operator.itemgetter(0)  # Same as lambda w: w[0]
groups = {k: list(g) for k, g in it.groupby(sorted(words, key=first), key=first)}
print(f"\ngroupby:       {groups}")
print(f"run lengths:   {[(ch, len(list(g))) for ch, g in it.groupby('aaabccdd')]}")

print(f"\npermutations:  {[''.join(p) for p in it.permutations('abc', 2)]}")
print(f"combinations:  {[''.join(c) for c in it.combinations('abcd', 2)]}")
print(f"product:       {list(it.product('ab', [0, 1]))}")

print(f"\nreduce(mul, 1..5) = {reduce(operator.mul, range(1, 6))}")
from_binary = partial(int, base=2)  # int(..., base=2) with base already set
print(f"partial: from_binary('1010') = {from_binary('1010')}")
