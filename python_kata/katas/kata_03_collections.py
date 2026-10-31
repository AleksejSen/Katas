# Kata: Collections - Brief code, verbose comments
#
# The built-ins (list, tuple, dict, set) cover most needs; the collections
# module adds a few specialised containers.
#
# Key concepts:
# - list: ordered, changeable. Fast at the end, slow at the front
# - tuple: fixed; can be a dict key
# - dict: key -> value lookup, keeps insertion order
# - set: unique items, fast `in`, union/intersection
# - deque: fast at both ends (queues)
# - Counter / defaultdict: counting and grouping
# - Assignment never copies: two names, one object
#
# THEORY
#
# Containers hold references
#   A list doesn't contain objects, it contains references to them. That is why
#   one list can mix types, and why a copy of the list still shares its items.
#
# Cost of common operations (n = number of items)
#       list:  x[i], append, pop()     O(1)    insert(0,..), pop(0), `in`  O(n)
#       deque: append/pop at both ends O(1)    x[i] in the middle          O(n)
#       dict:  d[k], d[k] = v, `in`    O(1) on average
#       set:   add, remove, `in`       O(1) on average
#   A list is a resizable array: append over-allocates spare room, so it is
#   O(1) on average; inserting at the front shifts every item.
#
# Hash tables (dict, set)
#   hash(key) picks a slot, so lookup doesn't scan. That needs two rules: a
#   key's hash never changes, and equal keys have equal hashes. Immutable
#   built-ins (int, str, tuple of immutables, frozenset) follow them; list and
#   dict are unhashable. Since 3.7 a dict keeps insertion order. keys() /
#   values() / items() are live views, not copies.
#
# Tuples
#   A tuple is an immutable sequence: a fixed record, a dict key, several
#   return values. The comma makes the tuple, not the brackets: (1) is an int,
#   (1,) is a tuple. Immutable is shallow: a list inside a tuple can change.
#
# Shallow vs deep copy
#   x.copy(), list(x) and x[:] copy only the outer container; the items are
#   shared. copy.deepcopy(x) copies recursively. [[0] * 3] * 2 repeats the
#   reference to one inner list, so both "rows" are the same object.
#
# Sorting
#   sorted() and list.sort() use Timsort: O(n log n), fast on partly sorted
#   data, and STABLE: equal items keep their order. So sort by the secondary
#   key first, then by the primary key. key= is called once per item.
#
# The collections helpers
#   Counter is a dict subclass that counts. defaultdict calls its factory from
#   __missing__ when a key is absent. Also worth knowing: OrderedDict
#   (move_to_end), ChainMap (layered lookups), namedtuple (tuple with names).

from collections import Counter, defaultdict, deque

print("=== Collections Kata ===\n")

# === list ===
nums = [5, 3, 8]
nums.append(1)
nums.insert(0, 7)  # Slow on big lists: shifts everything
print(f"list: {nums}, pop() -> {nums.pop()}, slice [1:3] -> {nums[1:3]}")
print(f"sorted copy: {sorted(nums)}, original: {nums}")
nums.sort()  # In place, returns None
print(f"sorted in place: {nums}")

# === tuple ===
point = (3, 4)
x, y = point  # Unpacking
print(f"\ntuple: {point}, x={x}, as dict key: { {point: 'here'} }")

# === dict ===
ages = {"alice": 30, "bob": 25}
ages["carol"] = 35
print(f"\ndict: {ages}")
print(f"get with default: {ages.get('dave', 'unknown')}")  # ages['dave'] -> KeyError
for name, age in ages.items():
    print(f"  {name}: {age}")
print(f"merge: {ages | {'erin': 22}}")

# === set ===
a, b = {1, 2, 3, 4}, {3, 4, 5}
print(f"\nunion {a | b}, intersection {a & b}, difference {a - b}")
print(f"dedupe: {set([3, 1, 3, 2, 1])}, empty set is set(), {{}} is a dict")

# === deque: queue ===
queue = deque([1, 2, 3])
queue.append(4)
print(f"\ndeque: popleft -> {queue.popleft()}, now {list(queue)}")
recent = deque(range(6), maxlen=3)  # Keeps only the last 3
print(f"last 3: {list(recent)}")

# === Counter and defaultdict ===
words = "the cat and the hat and the bat".split()
print(f"\nCounter most_common(2): {Counter(words).most_common(2)}")
by_letter = defaultdict(list)  # Missing key -> starts as []
for w in words:
    by_letter[w[0]].append(w)
print(f"defaultdict grouping: {dict(by_letter)}")

# === Aliasing vs copying ===
original = [1, 2]
alias = original          # Same list
copy = original.copy()    # New list
original.append(99)
print(f"\nalias sees change: {alias}, copy doesn't: {copy}")
grid = [[0] * 3] * 2      # Pitfall: both rows are the SAME list
grid[0][0] = 1
print(f"pitfall: {grid}, fix: {[[0] * 3 for _ in range(2)]}")
