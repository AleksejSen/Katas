// Kata: STL Containers - Brief code, verbose comments
//
// BUILD REQUIREMENTS:
// - C++23 standard (std::span requires C++20, structured binding C++17)
// - No special CMake args needed
// - No external dependencies
// - Compiler flags: -std=c++23
//
// IMPORTS:
// - <iostream>: Console output
// - <map>, <unordered_map>: Ordered/unordered associative containers
// - <set>, <unordered_set>: Ordered/unordered unique element containers
// - <deque>: Double-ended queue
// - <list>: Doubly linked list
// - <stack>, <queue>: Container adapters
// - <span>: Non-owning view (C++20)
// - <tuple>: Heterogeneous container
// - <string>: Text container
// - <string_view>: Non-owning string view (C++17)
// - <vector>: Dynamic array (for span examples)
//
// This kata demonstrates the most important STL containers that weren't covered
// in other katas. The focus is on understanding when to use each container and
// their key characteristics rather than exhaustive API coverage.
//
// Key containers covered:
// - std::map/std::unordered_map: Key-value associative containers
// - std::set/std::unordered_set: Unique element containers
// - std::deque: Double-ended queue (push/pop from both ends)
// - std::list: Doubly linked list (O(1) insert/remove anywhere)
// - std::stack/std::queue: Adapter containers (LIFO/FIFO)
// - std::span: Non-owning view over contiguous memory (C++20)
// - std::tuple: Fixed-size heterogeneous container
// - std::string: Text container with advanced operations

#include <iostream>
#include <map>
#include <unordered_map>
#include <set>
#include <unordered_set>
#include <deque>
#include <list>
#include <stack>
#include <queue>
#include <span>
#include <tuple>
#include <string>
#include <string_view>
#include <vector>
#include <algorithm>
#include <iterator>

int main() {
    std::cout << "=== STL Containers Kata ===\n\n";
    
    // === std::map (Ordered Associative Container) ===
    // Red-black tree implementation, keeps keys sorted. Use when you need:
    // - Ordered iteration over keys
    // - Range queries (lower_bound, upper_bound)
    // - O(log n) operations are acceptable
    std::map<std::string, int> ordered_map = {{"banana", 3}, {"apple", 5}, {"cherry", 2}};
    std::cout << "Ordered map (sorted keys): ";
    for (const auto& [key, value] : ordered_map) std::cout << key << ":" << value << " ";
    std::cout << "\n";

    // Operations on map
    ordered_map["date"] = 4;  // Insert/update with operator[]
    ordered_map.insert({"elderberry", 1});  // Insert (no overwrite if exists)
    ordered_map.emplace("fig", 6);  // In-place construction
    ordered_map.erase("banana");  // Remove by key
    auto it = ordered_map.find("cherry");  // O(log n) search
    if (it != ordered_map.end()) std::cout << "Found cherry: " << it->second << "\n";
    std::cout << "Count of 'apple': " << ordered_map.count("apple") << "\n";  // 0 or 1
    std::cout << "Map size: " << ordered_map.size() << "\n";
    std::cout << "Map after operations: ";
    for (const auto& [key, value] : ordered_map) std::cout << key << ":" << value << " ";
    std::cout << "\n";
    
    // === std::unordered_map (Hash Map) ===
    // Hash table implementation, no guaranteed order. Use when you need:
    // - Fast O(1) average lookup/insert/delete
    // - Order doesn't matter
    // - Average O(1) vs map's O(log n) - often faster for lookups, but every op
    //   pays a hashing cost, there is no ordering, and buckets/nodes give worse
    //   memory locality and higher memory overhead (measure before assuming)
    std::unordered_map<std::string, int> hash_map = {{"banana", 3}, {"apple", 5}, {"cherry", 2}};
    std::cout << "Unordered map (no order): ";
    for (const auto& [key, value] : hash_map) std::cout << key << ":" << value << " ";
    std::cout << "\n";

    // Operations on unordered_map
    hash_map["date"] = 4;  // Insert/update
    hash_map.insert({"elderberry", 1});
    hash_map.emplace("fig", 6);
    hash_map.erase("banana");
    auto hash_it = hash_map.find("cherry");  // O(1) average search
    if (hash_it != hash_map.end()) std::cout << "Found cherry: " << hash_it->second << "\n";
    std::cout << "Bucket count: " << hash_map.bucket_count() << "\n";
    std::cout << "Load factor: " << hash_map.load_factor() << "\n";
    std::cout << "Unordered map after operations: ";
    for (const auto& [key, value] : hash_map) std::cout << key << ":" << value << " ";
    std::cout << "\n\n";
    
    // === std::set (Ordered Set) ===
    // Red-black tree, unique elements in sorted order. Use when you need:
    // - Unique elements
    // - Ordered iteration
    // - Fast membership testing with ordering
    std::set<int> ordered_set = {5, 2, 8, 1, 9, 3};
    std::cout << "Ordered set (sorted): ";
    for (int n : ordered_set) std::cout << n << " ";
    std::cout << "\n";

    // Operations on set
    ordered_set.insert(4);  // Insert (no effect if exists)
    ordered_set.emplace(7);  // In-place construction
    ordered_set.erase(2);  // Remove by value
    bool contains = ordered_set.contains(5);  // C++20 membership test
    std::cout << "Contains 5: " << (contains ? "yes" : "no") << "\n";
    auto lower = ordered_set.lower_bound(4);  // First element >= 4
    auto upper = ordered_set.upper_bound(6);  // First element > 6
    std::cout << "Lower bound of 4: " << *lower << "\n";
    std::cout << "Upper bound of 6: " << *upper << "\n";
    std::cout << "Set size: " << ordered_set.size() << "\n";
    std::cout << "Set after operations: ";
    for (int n : ordered_set) std::cout << n << " ";
    std::cout << "\n";
    
    // === std::unordered_set (Hash Set) ===
    // Hash table, unique elements, no order. Use when you need:
    // - Fast O(1) average membership testing
    // - Unique elements
    // - Order doesn't matter
    std::unordered_set<int> unordered_set = {5, 2, 8, 1, 9, 3};
    std::cout << "Unordered set: ";
    for (int n : unordered_set) std::cout << n << " ";
    std::cout << "\n";

    // Operations on unordered_set
    unordered_set.insert(4);
    unordered_set.emplace(7);
    unordered_set.erase(2);
    bool ucontains = unordered_set.contains(5);  // C++20
    std::cout << "Contains 5: " << (ucontains ? "yes" : "no") << "\n";
    std::cout << "Bucket count: " << unordered_set.bucket_count() << "\n";
    std::cout << "Unordered set after operations: ";
    for (int n : unordered_set) std::cout << n << " ";
    std::cout << "\n\n";
    
    // === std::deque (Double-Ended Queue) ===
    // Dynamic array with segmented storage. Use when you need:
    // - O(1) push_front AND push_back (unlike vector)
    // - O(1) random access
    // - Good memory locality (better than list)
    std::deque<int> dq = {1, 2, 3};
    dq.push_front(0); dq.push_back(4);
    std::cout << "Deque after push_front/back: ";
    for (int n : dq) std::cout << n << " ";
    std::cout << "\n";

    // Operations on deque
    dq.emplace_front(-1);  // In-place construction at front
    dq.emplace_back(5);  // In-place construction at back
    dq.pop_front();  // Remove first element
    dq.pop_back();  // Remove last element
    dq[1] = 99;  // Random access assignment
    dq.at(2) = 88;  // Bounds-checked access
    std::cout << "Deque element at index 1: " << dq[1] << "\n";
    std::cout << "Deque front: " << dq.front() << ", back: " << dq.back() << "\n";
    std::cout << "Deque size: " << dq.size() << "\n";
    std::cout << "Deque after operations: ";
    for (int n : dq) std::cout << n << " ";
    std::cout << "\n\n";
    
    // === std::list (Doubly Linked List) ===
    // Node-based with pointers. Use when you need:
    // - O(1) insert/remove anywhere (given iterator)
    // - Stable iterators (insert invalidates none; erase/remove invalidates
    //   only iterators/references to the erased elements)
    // - Can afford pointer overhead and poor cache locality
    std::list<int> lst = {1, 2, 3, 4, 5};
    lst.push_front(0); lst.push_back(6);
    lst.insert(std::next(lst.begin(), 3), 99);
    lst.remove(99);
    std::cout << "List after modifications: ";
    for (int n : lst) std::cout << n << " ";
    std::cout << "\n";

    // Operations on list
    lst.emplace_front(-1);
    lst.emplace_back(7);
    lst.pop_front(); lst.pop_back();
    lst.insert(lst.begin(), 10);  // Insert at position
    lst.erase(std::next(lst.begin(), 2));  // Erase at position
    lst.remove(10);  // Remove all elements with value 10
    lst.reverse();  // Reverse the list
    lst.sort();  // Sort the list
    lst.unique();  // Remove consecutive duplicates
    std::cout << "List front: " << lst.front() << ", back: " << lst.back() << "\n";
    std::cout << "List size: " << lst.size() << "\n";
    std::cout << "List after operations: ";
    for (int n : lst) std::cout << n << " ";
    std::cout << "\n\n";
    
    // === std::stack (LIFO Adapter) ===
    // Adapter over deque/vector/list. Use when you need:
    // - Last-in-first-out semantics
    // - Only need push/pop/top operations
    std::stack<int> stk;
    stk.push(1); stk.push(2); stk.push(3);
    std::cout << "Stack top: " << stk.top() << " (LIFO)\n";

    // Operations on stack
    stk.emplace(4);  // In-place construction
    stk.pop();  // Remove top element
    std::cout << "Stack size: " << stk.size() << "\n";
    std::cout << "Stack empty: " << (stk.empty() ? "yes" : "no") << "\n";
    std::cout << "Stack elements (popping all): ";
    while (!stk.empty()) {
        std::cout << stk.top() << " ";
        stk.pop();
    }
    std::cout << "\n\n";
    
    // === std::queue (FIFO Adapter) ===
    // Adapter over deque/list. Use when you need:
    // - First-in-first-out semantics
    // - Only need push/pop/front/back operations
    std::queue<int> q;
    q.push(1); q.push(2); q.push(3);
    std::cout << "Queue front: " << q.front() << " (FIFO)\n";

    // Operations on queue
    q.emplace(4);  // In-place construction
    q.pop();  // Remove front element
    std::cout << "Queue front: " << q.front() << ", back: " << q.back() << "\n";
    std::cout << "Queue size: " << q.size() << "\n";
    std::cout << "Queue empty: " << (q.empty() ? "yes" : "no") << "\n";
    std::cout << "Queue elements (popping all): ";
    while (!q.empty()) {
        std::cout << q.front() << " ";
        q.pop();
    }
    std::cout << "\n\n";
    
    // === std::span (C++20) ===
    // Non-owning view over contiguous memory. Use when you need:
    // - Pass arrays/vectors without copying
    // - Slice views into existing data
    // - Zero-overhead abstraction
    std::vector<int> vec = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    std::span<int> full(vec);
    std::span<int> first_half = full.first(5);
    std::span<int> middle = full.subspan(2, 6);
    std::cout << "Span first half: ";
    for (int n : first_half) std::cout << n << " ";
    std::cout << "\nSpan middle: ";
    for (int n : middle) std::cout << n << " ";
    std::cout << "\n";

    // Operations on span
    std::span<int> last_half = full.last(5);
    std::cout << "Span last half: ";
    for (int n : last_half) std::cout << n << " ";
    std::cout << "\n";
    std::cout << "Span size: " << full.size() << "\n";
    std::cout << "Span size_bytes: " << full.size_bytes() << "\n";
    std::cout << "Span empty: " << (full.empty() ? "yes" : "no") << "\n";
    std::cout << "Span first element: " << full.front() << "\n";
    std::cout << "Span last element: " << full.back() << "\n";
    std::cout << "Span element at index 3: " << full[3] << "\n";
    std::cout << "\n";
    
    // === std::tuple ===
    // Fixed-size heterogeneous container. Use when you need:
    // - Group different types together
    // - Compile-time size known
    // - Structured binding for unpacking
    std::tuple<int, std::string, double> tup(42, "hello", 3.14);
    auto [num, text, val] = tup; // Structured binding
    std::cout << "Tuple unpacked: " << num << ", " << text << ", " << val << "\n";

    // Operations on tuple
    std::cout << "Tuple size: " << std::tuple_size<decltype(tup)>::value << "\n";
    std::cout << "First element (get<0>): " << std::get<0>(tup) << "\n";
    std::cout << "Second element (get<1>): " << std::get<1>(tup) << "\n";
    std::cout << "Third element (get<2>): " << std::get<2>(tup) << "\n";
    auto tup2 = std::make_tuple(100, "world", 2.71);
    tup = tup2;  // Assignment
    std::cout << "Tuple after assignment: " << std::get<0>(tup) << ", "
              << std::get<1>(tup) << ", " << std::get<2>(tup) << "\n";
    std::cout << "\n";
    
    // === std::string (Advanced) ===
    // Dynamic character array with rich API. Use when you need:
    // - Text manipulation and processing
    // - Search, replace, substring operations
    // - Integration with C-style strings
    std::string str = "Hello, World!";
    str.replace(str.find("World"), 5, "C++");
    str.erase(5, 1); // Remove comma
    std::cout << "String after modifications: " << str << "\n";

    // Operations on string
    str.append("!");  // Append to end
    str.push_back('?');  // Append single character
    str += " Welcome";  // Concatenation
    std::cout << "String after append: " << str << "\n";
    std::cout << "String length: " << str.length() << "\n";
    std::cout << "String capacity: " << str.capacity() << "\n";
    std::cout << "String empty: " << (str.empty() ? "yes" : "no") << "\n";
    std::cout << "Substring (0, 5): " << str.substr(0, 5) << "\n";
    std::cout << "Find 'C++': " << str.find("C++") << "\n";
    std::cout << "Contains 'Hello': " << (str.find("Hello") != std::string::npos ? "yes" : "no") << "\n";
    str.clear();  // Clear the string
    std::cout << "String after clear: '" << str << "' (empty: " << (str.empty() ? "yes" : "no") << ")\n";

    std::string_view view("Hello, World!"); // Non-owning view (C++17)
    std::cout << "String view: " << view.substr(0, 5) << "\n";
    std::cout << "String view length: " << view.length() << "\n";
    std::cout << "String view starts with 'Hello': " << (view.starts_with("Hello") ? "yes" : "no") << "\n";
    std::cout << "String view ends with 'World!': " << (view.ends_with("World!") ? "yes" : "no") << "\n";
    std::cout << "\n";
    
    // === Performance Characteristics ===
    std::cout << "=== Performance Summary ===\n";
    std::cout << "map:          O(log n) ops, ordered\n";
    std::cout << "unordered_map: O(1) avg ops, unordered\n";
    std::cout << "set:          O(log n) ops, unique ordered\n";
    std::cout << "unordered_set: O(1) avg ops, unique unordered\n";
    std::cout << "deque:        O(1) push_front/back, random access\n";
    std::cout << "list:         O(1) insert/remove, O(n) random access\n";
    std::cout << "stack/queue:  O(1) push/pop (adapters)\n";
    std::cout << "span:         O(1) view, no ownership\n";
    std::cout << "tuple:        O(1) access, compile-time size\n";
    
    return 0;
}