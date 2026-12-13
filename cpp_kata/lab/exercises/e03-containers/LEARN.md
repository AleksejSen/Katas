# Learn: standard containers

---

## 1. Overview

| Container | Structure | Access | Insert / erase | Ordered |
|-----------|-----------|--------|----------------|---------|
| `std::vector<T>` | One contiguous array | `[i]` O(1) | End O(1)*, middle O(n) | Insert order |
| `std::array<T, N>` | Fixed array, no heap | `[i]` O(1) | Not possible | - |
| `std::deque<T>` | Blocks of arrays | `[i]` O(1) | Both ends O(1) | Insert order |
| `std::list<T>` | Doubly linked list | No `[i]` | O(1) with an iterator | Insert order |
| `std::map<K, V>` | Balanced tree | `find` O(log n) | O(log n) | Sorted by key |
| `std::set<K>` | Balanced tree | `find` O(log n) | O(log n) | Sorted |
| `std::multimap`, `std::multiset` | Tree, duplicate keys permitted | O(log n) | O(log n) | Sorted |
| `std::unordered_map<K, V>` | Hash table | O(1) average | O(1) average | No order |
| `std::unordered_set<K>` | Hash table | O(1) average | O(1) average | No order |

\* "amortized": usually O(1), sometimes a full reallocation.

**Rule:** use `std::vector` first. It is the fastest container for most
tasks, because the CPU cache likes contiguous memory. Use another container
when you have a clear reason.

| You need | Use |
|----------|-----|
| A list of items | `std::vector` |
| A size that is known when you compile | `std::array` |
| Add and remove at both ends (a queue, a window) | `std::deque` |
| Look up by a key, sorted output | `std::map` |
| Look up by a key, fastest, order not important | `std::unordered_map` |
| "Did I see this before?" | `std::unordered_set` |
| Always get the smallest or largest item | `std::priority_queue` |
| A view of contiguous data, without ownership | `std::span` |

## 2. std::vector

```cpp
std::vector<int> v;               // empty
std::vector<int> v(5);            // 5 zeros
std::vector<int> v(5, 7);         // 5 sevens
std::vector<int> v{5, 7};         // two elements: 5 and 7   (braces!)

v.push_back(1);   v.emplace_back(1);   v.pop_back();
v.insert(v.begin() + 2, 9);       v.erase(v.begin());
v.front();  v.back();  v[i];  v.at(i);    // at() checks the index and throws
v.size();   v.empty();  v.clear();
v.reserve(100);                   // allocate memory, size does not change
v.capacity();                     // allocated places
v.resize(10);                     // change the size
v.data();                         // pointer to the first element
```

**Iterator invalidation.** When `size()` becomes larger than `capacity()`,
the vector allocates a new array and moves the elements. Then **all**
pointers, references and iterators to elements are invalid. `erase` and
`insert` invalidate the iterators at and after the position.

```cpp
for (int x : v) v.push_back(x);   // UB: the loop uses iterators to old memory

const std::size_t n = v.size();   // OK: use indexes, and only the old elements
for (std::size_t i = 0; i < n; ++i) v.push_back(v[i]);
```

## 3. Erase elements: erase_if

```cpp
// C++20: one call, correct and fast
std::erase_if(v, [](int x) { return x % 2 == 0; });
std::erase(v, 0);                  // remove all zeros

// Before C++20: the erase-remove idiom
v.erase(std::remove_if(v.begin(), v.end(), pred), v.end());

// With an iterator loop: use the return value of erase
for (auto it = v.begin(); it != v.end(); ) {
    if (*it % 2 == 0) it = v.erase(it);   // erase returns the next iterator
    else ++it;
}
```

`std::erase_if` also works for `std::map`, `std::set`, `std::deque`,
`std::list`, `std::string` and the unordered containers.

## 4. std::map and std::set

```cpp
std::map<std::string, int> m;
m["apple"] = 3;                     // insert or change
m.insert({"pear", 1});              // insert, only if the key is not there
m.try_emplace("fig", 7);            // the same, better
m.insert_or_assign("fig", 8);       // insert or change
m.erase("pear");

m.contains("apple");                // C++20: true / false
m.count("apple");                   // 0 or 1
auto it = m.find("apple");          // iterator, or m.end()
if (it != m.end()) it->second += 1;
m.at("apple");                      // throws std::out_of_range if not there

for (const auto& [key, value] : m) { ... }   // sorted by key
```

**Caution:** `m[key]` inserts `key` with a default value (`0`, `""`) if the
key is not there. Thus you cannot use `[]` on a `const` map, and a "read"
with `[]` can change the map. To read, use `find`, `contains` or `at`.

This insert is useful for counting:

```cpp
for (const auto& w : words) ++freq[w];   // a new word starts at 0
```

`insert` returns a pair: an iterator and a `bool` (true if it inserted):

```cpp
std::set<int> seen;
if (!seen.insert(x).second) { /* x was already in the set */ }
```

**Custom order.** Give a comparator type as the last template argument. It
must be a "strict weak order": like `<`, never like `<=`.

```cpp
struct ByLength {
    bool operator()(const std::string& a, const std::string& b) const {
        if (a.size() != b.size()) return a.size() < b.size();
        return a < b;              // the same length: alphabetical
    }
};
std::set<std::string, ByLength> s;
std::map<int, std::string, std::greater<int>> desc;   // largest key first
```

Two keys are "equal" for a set when neither is less than the other. Thus a
comparator that compares only the length treats `"pear"` and `"kiwi"` as the
same key.

## 5. multimap and equal_range

```cpp
std::multimap<std::string, std::string> book{{"ann", "111"}, {"ann", "333"}};
book.insert({"ann", "555"});              // duplicates are permitted
auto [first, last] = book.equal_range("ann");   // all entries with this key
for (auto it = first; it != last; ++it) use(it->second);
book.count("ann");                        // 3
```

Also for sorted ranges: `lower_bound(k)` (first `>= k`), `upper_bound(k)`
(first `> k`).

## 6. Unordered containers and hashing

```cpp
std::unordered_map<std::string, int> u;   // the same interface as std::map
std::unordered_set<int> seen;
seen.reserve(1000);                       // avoid a rehash
```

A hash table puts each key in a "bucket" by its hash value. If many keys
have the same hash, they go into one bucket, and a look-up becomes O(n).

For your own type, give a hash and `==`:

```cpp
struct Point {
    int x, y;
    bool operator==(const Point&) const = default;
};

struct PointHash {
    std::size_t operator()(const Point& p) const {
        std::size_t h1 = std::hash<int>{}(p.x);
        std::size_t h2 = std::hash<int>{}(p.y);
        return h1 ^ (h2 + 0x9e3779b97f4a7c15ULL + (h1 << 6) + (h1 >> 2));   // boost::hash_combine
    }
};

std::unordered_set<Point, PointHash> points;
```

Do not use `h1 ^ h2`: then `{1, 2}` and `{2, 1}` have the same hash, and all
points with `x == y` hash to 0.

You can also specialize `std::hash<Point>`. Then you do not need the second
template argument.

## 7. std::array and std::span

```cpp
std::array<int, 26> counts{};       // {} sets all to 0. Without {}: random values
counts[2] = 5;  counts.size();  counts.fill(0);
```

`std::array` has a fixed size and no heap allocation. Unlike a C array, you
can copy it, return it, and compare it.

`std::span<T>` (C++20) is a view of contiguous elements, like `string_view`
for any type:

```cpp
int sum(std::span<const int> v) {     // accepts vector, array, C array
    int s = 0;
    for (int x : v) s += x;
    return s;
}
sum(vec);  sum(arr);  int c[] = {1, 2}; sum(c);

v.subspan(2, 3);   v.first(3);   v.last(2);   // smaller views, no copy
```

Use `std::span<const T>` to read, and `std::span<T>` to change the elements.

## 8. Adaptors: stack, queue, priority_queue

```cpp
std::stack<int> s;   s.push(1);  s.top();   s.pop();        // LIFO
std::queue<int> q;   q.push(1);  q.front(); q.pop();        // FIFO

std::priority_queue<int> maxq;                              // top() = largest
std::priority_queue<int, std::vector<int>, std::greater<int>> minq;   // top() = smallest
minq.push(5);  minq.top();  minq.pop();
std::priority_queue<int, std::vector<int>, std::greater<int>> h(v.begin(), v.end());  // O(n) build
```

`pop()` returns nothing. Read `top()` first. A priority queue is a binary
heap: `push` and `pop` are O(log n).

## 9. Other things to know

- `std::deque`: `push_front`, `pop_front`, `push_back`, `pop_back` are O(1).
  A sliding window adds at the back and removes at the front.
- `std::list`: use it only if you need stable iterators or `splice`. It is
  slow to iterate.
- C++23 adds `std::flat_map` and `std::flat_set`: sorted vectors with a map
  interface. They are fast for look-ups in small and medium sets.
- `emplace_back(args...)` builds the element in place. `push_back(obj)`
  copies or moves an object that exists.
