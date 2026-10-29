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
