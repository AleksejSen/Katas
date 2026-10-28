// Kata: SFINAE & Type Traits - Pre-Concepts Metaprogramming (C++11/14)
// Concepts: std::enable_if, std::declval, void_t expression detection, type
// traits, lazy filter view + pipe emulation (pre-C++20 Concepts/Ranges)
// Compile: g++ -std=c++14 kata_sfinae.cpp -o kata_sfinae (C++14 minimum)

#include <algorithm>
#include <cctype>
#include <iostream>
#include <numeric>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

// ============================================================================
// PRE-C++20 CONSTRAINT INFRASTRUCTURE (SFINAE & Type Traits)
// ============================================================================

// 1. Numeric trait (C++11)
template <typename T>
struct is_numeric
    : std::integral_constant<bool, std::is_integral<T>::value ||
                                       std::is_floating_point<T>::value> {};

// 2. Container trait using expression SFINAE (void_t pattern)
// std::void_t is C++17; this plain alias was underspecified before (CWG 1558)
template <typename...> using void_t = void;

template <typename T, typename = void> struct is_container : std::false_type {};

template <typename T>
struct is_container<T, void_t<typename T::value_type,
                              decltype(std::declval<const T &>().size()),
                              decltype(std::declval<T &>().begin()),
                              decltype(std::declval<T &>().end())>>
    : std::true_type {};

// 3. Addable trait
template <typename T, typename = void> struct is_addable : std::false_type {};

template <typename T>
struct is_addable<T, void_t<decltype(std::declval<T>() + std::declval<T>())>>
    : std::true_type {};

// ============================================================================
// GENERIC FUNCTIONS CONSTRAINED VIA SFINAE (std::enable_if)
// ============================================================================

// Generic function with numeric constraint
template <typename T,
          typename std::enable_if<is_numeric<T>::value, int>::type = 0>
T add(T a, T b) {
  return a + b;
}

// Container processing with custom type constraint
template <typename C,
          typename std::enable_if<is_container<C>::value, int>::type = 0>
void print_container(const C &container) {
  for (const auto &item : container) {
    std::cout << item << " ";
  }
  std::cout << "\n";
}

// Function with multiple combined requirements
template <typename T,
          typename std::enable_if<is_addable<T>::value &&
                                      std::is_copy_constructible<T>::value &&
                                      std::is_copy_assignable<T>::value,
                                  int>::type = 0>
T multiply_add(T a, T b, T c) {
  return (a + b) * c;
}

// ============================================================================
// COMPLEX MULTI-METHOD DETECTION TRAIT (Equivalent to AdvancedGraphic)
// ============================================================================

template <typename T, typename = void>
struct is_advanced_graphic : std::false_type {};

template <typename T>
struct is_advanced_graphic<
    T,
    void_t<
        // 1. Enforce Associated Nested Type
        typename T::id_type,
        // 2. No arguments, returns exactly void
        typename std::enable_if<std::is_same<
            decltype(std::declval<T &>().render()), void>::value>::type,
        // 3. Takes arguments, returns something convertible to bool
        typename std::enable_if<
            std::is_convertible<decltype(std::declval<T &>().move_to(
                                    std::declval<int>(), std::declval<int>())),
                                bool>::value>::type,
        // 4. Enforces const-correctness and yields the nested associated type
        typename std::enable_if<
            std::is_same<decltype(std::declval<const T &>().get_identifier()),
                         typename T::id_type>::value>::type,
        // 5. Takes a string argument, returns exactly void
        typename std::enable_if<
            std::is_same<decltype(std::declval<T &>().set_label(
                             std::declval<std::string>())),
                         void>::value>::type,
        // 6. Bounding box: returns something convertible to std::pair<int, int>
        typename std::enable_if<std::is_convertible<
            decltype(std::declval<T &>().get_bounds()),
            std::pair<int, int>>::value>::type>> : std::true_type {};

// Concrete class that fully complies with AdvancedGraphic
class Widget {
public:
  using id_type = std::string;

private:
  int m_x = 0, m_y = 0;
  id_type m_id;
  std::string m_label = "None";
  int m_width = 100, m_height = 50;

public:
  Widget(id_type id) : m_id(id) {}
  void render() {
    std::cout << "[" << m_id << " (" << m_label << ")] Rendered at Position ("
              << m_x << ", " << m_y << ")\n";
  }
  bool move_to(int x, int y) {
    m_x = x;
    m_y = y;
    return true;
  }
  id_type get_identifier() const { return m_id; }
  void set_label(std::string label) { m_label = label; }
  std::pair<int, int> get_bounds() const { return {m_width, m_height}; }
};

class BadWidget {
public:
  // MISSING: id_type
  void render() {}
  void move_to(int, int) {}
  std::string get_identifier() { return "bad_id"; } // MISSING: const
  void set_label(std::string) {}
};

// Static Assertions for compile-time validation diagnostics (C++11/14 variant)
static_assert(is_advanced_graphic<Widget>::value,
              "Widget should perfectly satisfy AdvancedGraphic!");
static_assert(!is_advanced_graphic<BadWidget>::value,
              "BadWidget must NOT satisfy AdvancedGraphic!");
static_assert(is_numeric<int>::value && !is_numeric<std::string>::value,
              "is_numeric sanity check");
static_assert(is_container<std::vector<int>>::value &&
                  !is_container<int>::value,
              "is_container sanity check");

// Function constrained using SFINAE parameter mapping
template <typename T,
          typename std::enable_if<is_advanced_graphic<T>::value, int>::type = 0>
void update_and_draw(T &element) {
  std::cout << "Initializing element: " << element.get_identifier() << "\n";
  element.set_label("Active UI");
  if (element.move_to(100, 200)) {
    element.render();
  }
}

// ============================================================================
// SIMULATED RANGES & VIEWS VIA LAZY ITERATORS (Pre-C++20 Pipeline emulation)
// ============================================================================

namespace emulation {
// Basic structural equivalent of a lazy filter adapter
// WARNING: stores a reference to the source range - piping a temporary
// (e.g. std::vector<int>{...} | filter) leaves the view dangling.
template <typename Range, typename Predicate> class filter_view {
  const Range &src;
  Predicate pred;

public:
  filter_view(const Range &r, Predicate p) : src(r), pred(p) {}

  struct iterator {
    typename Range::const_iterator curr;
    typename Range::const_iterator end;
    Predicate pred;

    iterator &operator++() {
      do {
        ++curr;
      } while (curr != end && !pred(*curr));
      return *this;
    }
    const auto &operator*() const { return *curr; }
    bool operator!=(const iterator &other) const { return curr != other.curr; }
  };

  iterator begin() const {
    auto it = src.begin();
    while (it != src.end() && !pred(*it)) {
      ++it;
    }
    return iterator{it, src.end(), pred};
  }
  iterator end() const { return iterator{src.end(), src.end(), pred}; }
};

// Structural helper to allow the pipe | operator composition
template <typename Predicate> struct filter_closure {
  Predicate pred;
};

template <typename Range, typename Predicate>
filter_view<Range, Predicate> operator|(const Range &r,
                                        filter_closure<Predicate> closure) {
  return filter_view<Range, Predicate>(r, closure.pred);
}
} // namespace emulation

// ============================================================================

int main() {
  std::cout << "=== Legacy SFINAE and Pre-Ranges Template Alternatives ===\n\n";

  std::cout << "=== SFINAE Constraints ===\n";
  std::cout << "add(3, 4) = " << add(3, 4) << "\n";
  std::cout << "add(3.5, 2.5) = " << add(3.5, 2.5) << "\n";

  std::vector<int> numbers = {1, 2, 3, 4, 5};
  std::cout << "Container: ";
  print_container(numbers);

  std::cout << "multiply_add(2, 3, 4) = " << multiply_add(2, 3, 4) << "\n";

  std::cout << "\n=== Multi-Method SFINAE Trait Assertions ===\n";
  Widget my_button("btn_01");
  update_and_draw(my_button);

  std::cout << "\n=== Manual Range Emulation (Pre-C++20 Pipe Pattern) ===\n";
  std::vector<int> data = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  // Filter simulation using custom lazy operator overloading
  auto is_even = [](int n) { return n % 2 == 0; };
  auto even_numbers =
      data | emulation::filter_closure<decltype(is_even)>{is_even};

  std::cout << "Even numbers: ";
  for (int n : even_numbers) {
    std::cout << n << " ";
  }
  std::cout << "\n";

  std::cout
      << "\n=== Standard STL Algorithm Equivalents (Eager evaluation) ===\n";

  // In C++11/14, ranges algorithms didn't exist; we had to pass explicit
  // iterators (.begin(), .end())
  bool has_even = std::any_of(data.begin(), data.end(), is_even);
  std::cout << "Has even numbers: " << (has_even ? "yes" : "no") << "\n";

  auto all_positive =
      std::all_of(data.begin(), data.end(), [](int n) { return n > 0; });
  std::cout << "All positive: " << (all_positive ? "yes" : "no") << "\n";

  // fold_left fallback using std::accumulate
  auto sum = std::accumulate(data.begin(), data.end(), 0, std::plus<int>());
  std::cout << "Sum: " << sum << "\n";

  return 0;
}
