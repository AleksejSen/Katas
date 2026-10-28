# Kata: itertools & functools - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (itertools.batched)
# - No external dependencies
#
# IMPORTS:
# - itertools: lazy iterator building blocks (the STL algorithms / views of Python)
# - functools: reduce, partial, singledispatch, cached_property, cmp_to_key
# - operator: function versions of operators (add, mul, itemgetter)
#
# itertools and functools are the toolkit for functional-style data
# processing. Everything in itertools is lazy and composes like C++ range
# adaptors.
#
# Key concepts:
# - Infinite: count, cycle, repeat
# - Slicing/filtering: islice, takewhile, dropwhile, filterfalse, compress
# - Combining: chain, zip_longest, product, pairwise, batched
# - Grouping: groupby (needs sorted input!), accumulate
# - Combinatorics: permutations, combinations
# - functools: reduce, partial, cache, cached_property, singledispatch,
#   total_ordering, cmp_to_key

import itertools as it
import operator
from functools import cached_property, cmp_to_key, partial, reduce, singledispatch


@singledispatch
def to_text(value: object) -> str:
    # === singledispatch: overload by first argument's type ===
    return f"object:{value!r}"


@to_text.register
def _(value: int) -> str:
    return f"int:{value:,}"


@to_text.register
def _(value: list) -> str:
    return "list:[" + ", ".join(to_text(v) for v in value) + "]"


class Dataset:
    def __init__(self, values: list[int]) -> None:
        self.values = values

    # Computed on first access, then stored on the instance (no recomputation)
    @cached_property
    def stats(self) -> dict[str, float]:
        print("  (computing stats...)")
        return {"min": min(self.values), "max": max(self.values), "mean": sum(self.values) / len(self.values)}


def main() -> None:
    print("=== itertools & functools Kata ===\n")
    nums = [1, 2, 3, 4, 5, 6, 7, 8]

    print("--- Infinite iterators (always limit them!) ---")
    print(f"count(10, 5):  {list(it.islice(it.count(10, 5), 4))}")
    print(f"cycle('ab'):   {list(it.islice(it.cycle('ab'), 5))}")
    print(f"repeat(0, 3):  {list(it.repeat(0, 3))}\n")

    print("--- Filtering ---")
    print(f"takewhile <4:  {list(it.takewhile(lambda n: n < 4, nums))}")
    print(f"dropwhile <4:  {list(it.dropwhile(lambda n: n < 4, nums))}")
    print(f"filterfalse even: {list(it.filterfalse(lambda n: n % 2 == 0, nums))}")
    print(f"compress:      {list(it.compress('abcd', [1, 0, 1, 0]))}")
    print(f"islice [2:6:2]: {list(it.islice(nums, 2, 6, 2))}\n")

    print("--- Combining ---")
    print(f"chain:         {list(it.chain([1, 2], 'ab', (3,)))}")
    print(f"chain.from_iterable: {list(it.chain.from_iterable([[1, 2], [3]]))}")
    print(f"zip_longest:   {list(it.zip_longest('abc', [1], fillvalue='-'))}")
    print(f"pairwise:      {list(it.pairwise([1, 4, 9, 16]))}")
    print(f"batched(3):    {list(it.batched(nums, 3))}")
    print(f"product:       {list(it.product('ab', [0, 1]))}\n")

    print("--- Accumulate & groupby ---")
    print(f"running sum:   {list(it.accumulate(nums))}")
    print(f"running max:   {list(it.accumulate([3, 1, 4, 1, 5], max))}")
    words = ["apple", "avocado", "banana", "blueberry", "cherry", "apricot"]
    # groupby only groups ADJACENT equal keys -> sort by the same key first
    key = operator.itemgetter(0)
    grouped = {k: list(g) for k, g in it.groupby(sorted(words, key=key), key=key)}
    print(f"groupby:       {grouped}")
    # Run-length encoding: a classic groupby use
    print(f"RLE 'aaabccdd': {[(ch, len(list(g))) for ch, g in it.groupby('aaabccdd')]}\n")

    print("--- Combinatorics ---")
    print(f"permutations('abc', 2): {[''.join(p) for p in it.permutations('abc', 2)]}")
    print(f"combinations('abcd', 2): {[''.join(c) for c in it.combinations('abcd', 2)]}\n")

    print("--- functools ---")
    print(f"reduce(mul):   {reduce(operator.mul, range(1, 6))}  (5!)")
    print(f"reduce w/ init: {reduce(lambda acc, w: acc + len(w), words, 0)}")
    int_from_bin = partial(int, base=2)
    print(f"partial(int, base=2)('1010') = {int_from_bin('1010')}")
    print(f"singledispatch: {to_text(1234567)} | {to_text([1, 'x'])} | {to_text(3.5)}")

    # cmp_to_key adapts an old-style comparator (-1/0/1) for sorted()
    def by_len_then_alpha(a: str, b: str) -> int:
        return (len(a) - len(b)) or ((a > b) - (a < b))

    print(f"cmp_to_key:    {sorted(words, key=cmp_to_key(by_len_then_alpha))}")

    ds = Dataset([4, 8, 15, 16, 23, 42])
    print(f"cached_property: {ds.stats}")
    print(f"second access:   {ds.stats['mean']}")


if __name__ == "__main__":
    main()
