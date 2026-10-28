# Kata: Collections - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.9+ (dict | merge operator)
# - No external dependencies
#
# IMPORTS:
# - collections: deque, Counter, defaultdict, OrderedDict, namedtuple, ChainMap
# - heapq: priority queue on top of a list
# - bisect: binary search / insertion in sorted lists
# - copy: shallow vs deep copy
#
# The built-in containers (list, tuple, dict, set) cover 90% of needs; the
# collections module fills the gaps. Pick by access pattern, exactly like
# choosing between std::vector, std::deque, std::unordered_map, std::set.
#
# Key concepts:
# - list: dynamic array. O(1) append/pop at end, O(n) insert/pop at front
# - tuple: immutable, hashable (if elements are) -> usable as dict keys
# - dict: hash map, insertion-ordered since 3.7, O(1) average lookup
# - set / frozenset: hash set, O(1) membership, set algebra
# - deque: O(1) append/pop on both ends (queues, sliding windows)
# - Counter / defaultdict: counting and grouping without boilerplate
# - heapq: min-heap priority queue; bisect: sorted list maintenance
# - Mutability and aliasing: assignment never copies

import bisect
import copy
import heapq
from collections import ChainMap, Counter, OrderedDict, defaultdict, deque, namedtuple


def main() -> None:
    print("=== Collections Kata ===\n")

    # === list ===
    nums = [5, 3, 8]
    nums.append(1)  # O(1) amortized
    nums.extend([9, 2])  # Append many
    nums.insert(0, 7)  # O(n) - shifts everything
    print(f"list: {nums}, pop(): {nums.pop()}, pop(0): {nums.pop(0)}")
    nums.remove(8)  # Remove first occurrence by VALUE (ValueError if missing)
    print(f"after remove(8): {nums}, index(3)={nums.index(3)}")
    print(f"sorted copy: {sorted(nums)}, original: {nums}")
    nums.sort(reverse=True)  # In-place, returns None!
    print(f"sorted in place desc: {nums}")
    print(f"slicing: {nums[1:3]}, min={min(nums)}, max={max(nums)}, sum={sum(nums)}\n")

    # === tuple ===
    point = (3, 4)
    single = (42,)  # The comma makes the tuple, not the parentheses
    print(f"tuple: {point}, single: {single}, hashable key: { {point: 'here'} }")
    Point = namedtuple("Point", "x y")  # Tuple with named fields
    p = Point(1, 2)
    print(f"namedtuple: {p}, p.x={p.x}, _replace: {p._replace(y=5)}\n")

    # === dict ===
    ages = {"alice": 30, "bob": 25}
    ages["carol"] = 35  # Insert / overwrite
    print(f"dict: {ages}")
    print(f"get with default: {ages.get('dave', 'unknown')}")
    # ages['dave'] -> KeyError. Use `in` to check first, or .get()
    print(f"'bob' in ages: {'bob' in ages}")
    for name, age in ages.items():  # keys(), values(), items() are live views
        print(f"  {name}: {age}")
    print(f"setdefault: {ages.setdefault('dave', 40)}, pop: {ages.pop('dave')}")
    print(f"merge with |: {ages | {'erin': 22}}")
    print(f"sorted by value: {dict(sorted(ages.items(), key=lambda kv: kv[1]))}\n")

    # === set ===
    a, b = {1, 2, 3, 4}, {3, 4, 5}
    print(f"union {a | b}, intersection {a & b}, difference {a - b}, symmetric {a ^ b}")
    print(f"subset: {{1, 2}} <= a: { {1, 2} <= a}")
    print(f"dedupe preserving order: {list(dict.fromkeys([3, 1, 3, 2, 1]))}")
    print(f"empty set is set(), not {{}}: {type(set()).__name__} vs {type({}).__name__}")
    print(f"frozenset (hashable): {frozenset({1, 2})}\n")

    # === deque ===
    # Use as a queue (FIFO). list.pop(0) is O(n); deque.popleft() is O(1).
    queue = deque([1, 2, 3])
    queue.append(4)
    queue.appendleft(0)
    print(f"deque: {queue}, popleft: {queue.popleft()}, pop: {queue.pop()}")
    recent = deque(maxlen=3)  # Bounded: oldest items fall off
    for i in range(6):
        recent.append(i)
    print(f"last 3: {list(recent)}")
    queue.rotate(1)
    print(f"rotated: {queue}\n")

    # === Counter ===
    words = "the cat and the hat and the bat".split()
    counts = Counter(words)
    print(f"Counter: {counts}")
    print(f"most_common(2): {counts.most_common(2)}, missing key -> {counts['dog']}")
    print(f"letter counts: {Counter('mississippi')}\n")

    # === defaultdict ===
    # Calls the factory for missing keys: no more "if key not in d: d[key] = []"
    by_letter = defaultdict(list)
    for w in words:
        by_letter[w[0]].append(w)
    print(f"defaultdict(list): {dict(by_letter)}\n")

    # === OrderedDict and ChainMap ===
    od = OrderedDict.fromkeys("abc")
    od.move_to_end("a")  # Useful for LRU caches
    print(f"OrderedDict after move_to_end: {list(od)}")
    defaults = {"color": "red", "size": 1}
    user = {"size": 3}
    config = ChainMap(user, defaults)  # Lookup searches maps in order
    print(f"ChainMap: color={config['color']}, size={config['size']}\n")

    # === heapq (priority queue) ===
    tasks: list[tuple[int, str]] = []
    heapq.heappush(tasks, (3, "low"))
    heapq.heappush(tasks, (1, "urgent"))
    heapq.heappush(tasks, (2, "normal"))
    print(f"pop order: {[heapq.heappop(tasks)[1] for _ in range(3)]}")
    print(f"nlargest(2): {heapq.nlargest(2, [5, 1, 9, 3])}\n")

    # === bisect (sorted list) ===
    scores = [10, 20, 30, 40]
    bisect.insort(scores, 25)
    print(f"insort 25: {scores}, bisect_left(30) = {bisect.bisect_left(scores, 30)}\n")

    # === Aliasing and copying ===
    # Assignment binds another name to the SAME object.
    original = [[1, 2], [3, 4]]
    alias = original
    shallow = original.copy()  # Same as list(original) or original[:]
    deep = copy.deepcopy(original)
    original[0].append(99)
    print(f"alias: {alias}")
    print(f"shallow (inner lists shared): {shallow}")
    print(f"deep (fully independent): {deep}")
    # Classic pitfall: [[0] * 3] * 2 repeats the SAME inner list
    grid = [[0] * 3] * 2
    grid[0][0] = 1
    print(f"pitfall grid: {grid}, correct: {[[0] * 3 for _ in range(2)]}")


if __name__ == "__main__":
    main()
