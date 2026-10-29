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
