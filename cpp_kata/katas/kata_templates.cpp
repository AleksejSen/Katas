// Kata: Templates - From Basics to Variadic Metaprogramming
// Concepts: Function/class templates, NTTPs, specialization, alias & variable
// templates, template template parameters, CTAD, variadic templates, fold
// expressions, perfect forwarding, index_sequence, type lists, class-type
// NTTPs, C++23 deducing this, type traits (custom + standard, tag dispatch)
// Compile: g++ -std=c++23 kata_templates.cpp -o kata_templates

#include <array>
#include <concepts>
#include <cstddef>
#include <deque>
#include <iostream>
#include <list>
#include <memory>
#include <string>
#include <string_view>
#include <tuple>
#include <type_traits>
#include <utility>
#include <vector>

// ============================================================================
// 1. FUNCTION TEMPLATES - Deduction, Explicit Args, Overloading
// ============================================================================

// Basic function template: T is deduced from the arguments
template <typename T> T max_of(T a, T b) { return a > b ? a : b; }

// Two independent type params: return type computed with std::common_type_t
template <typename A, typename B>
std::common_type_t<A, B> max_mixed(A a, B b) {
  return a > b ? a : b;
}

// Non-template overload is preferred over template on exact match
const char *max_of(const char *a, const char *b) {
  return std::string_view(a) > std::string_view(b) ? a : b;
}

// Template parameter that cannot be deduced must be given explicitly
template <typename To, typename From> To convert(From value) {
  return static_cast<To>(value);
}

// ============================================================================
// 2. CLASS TEMPLATES - Type and Non-Type Template Parameters (NTTP)
// ============================================================================

// Fixed-capacity stack: type param + NTTP with a default
template <typename T, std::size_t Capacity = 8> class FixedStack {
  std::array<T, Capacity> m_data{};
  std::size_t m_size = 0;

public:
  static constexpr std::size_t capacity = Capacity;

  constexpr bool push(const T &value) {
    if (m_size == Capacity)
      return false;
    m_data[m_size++] = value;
    return true;
  }

  constexpr T pop() { return m_data[--m_size]; }
  constexpr std::size_t size() const { return m_size; }
  constexpr bool empty() const { return m_size == 0; }
};

// Templates are fully usable at compile time
constexpr int fixed_stack_sum() {
  FixedStack<int, 4> s;
  s.push(1);
  s.push(2);
  s.push(3);
  int sum = 0;
  while (!s.empty())
    sum += s.pop();
  return sum;
}
static_assert(fixed_stack_sum() == 6);
static_assert(FixedStack<int>::capacity == 8, "default NTTP is 8");

// `auto` NTTP (C++17): value of any structural type
template <auto Value> struct Constant {
  static constexpr auto value = Value;
  using type = decltype(Value);
};
static_assert(std::is_same_v<Constant<42>::type, int>);
static_assert(std::is_same_v<Constant<'x'>::type, char>);

// ============================================================================
// 3. SPECIALIZATION - Full and Partial
// ============================================================================

// Primary template
template <typename T> struct TypeName {
  static constexpr std::string_view value = "unknown";
};

// Full (explicit) specializations
template <> struct TypeName<int> {
  static constexpr std::string_view value = "int";
};
template <> struct TypeName<double> {
  static constexpr std::string_view value = "double";
};
template <> struct TypeName<std::string> {
  static constexpr std::string_view value = "std::string";
};

// Partial specializations (class templates only - not functions!)
template <typename T> struct TypeName<T *> {
  static constexpr std::string_view value = "pointer";
};
template <typename T> struct TypeName<std::vector<T>> {
  static constexpr std::string_view value = "vector";
};
template <typename T, std::size_t N> struct TypeName<T[N]> {
  static constexpr std::string_view value = "array";
};

static_assert(TypeName<int>::value == "int");
static_assert(TypeName<float>::value == "unknown");
static_assert(TypeName<int *>::value == "pointer");
static_assert(TypeName<std::vector<double>>::value == "vector");
static_assert(TypeName<int[5]>::value == "array");

// Writing our own type trait with partial specialization
template <typename T> struct remove_all_pointers {
  using type = T;
};
template <typename T> struct remove_all_pointers<T *> {
  using type = typename remove_all_pointers<T>::type; // recurse
};
static_assert(
    std::is_same_v<typename remove_all_pointers<int ***>::type, int>);

// Function template full specialization (allowed, but overloading is usually
// preferred)
template <typename T> std::string describe(T) { return "generic"; }
template <> std::string describe<bool>(bool b) {
  return b ? "bool:true" : "bool:false";
}

// ============================================================================
// 4. ALIAS TEMPLATES and VARIABLE TEMPLATES
// ============================================================================

// Alias templates: shorthand for complex types
template <typename T> using Ptr = std::unique_ptr<T>;
template <typename V> using StringMap = std::vector<std::pair<std::string, V>>;

// Our own _t helper, like the standard library does
template <typename T>
using remove_all_pointers_t = typename remove_all_pointers<T>::type;
static_assert(std::is_same_v<remove_all_pointers_t<char **>, char>);

// Variable templates (C++14): parametrized constants
template <typename T> constexpr T pi = T(3.1415926535897932385L);
template <typename T> constexpr bool is_pointer_like_v = std::is_pointer_v<T>;
template <typename T>
constexpr bool is_pointer_like_v<std::unique_ptr<T>> = true; // specialized!

static_assert(is_pointer_like_v<int *>);
static_assert(is_pointer_like_v<std::unique_ptr<int>>);
static_assert(!is_pointer_like_v<int>);

// Compile-time recursion with a variable template
template <unsigned N> constexpr unsigned long long factorial = N * factorial<N - 1>;
template <> constexpr unsigned long long factorial<0> = 1;
static_assert(factorial<5> == 120);

// ============================================================================
// 5. TEMPLATE TEMPLATE PARAMETERS
// ============================================================================

// Container is itself a template; we pick the element type
template <template <typename...> class Container, typename T>
class Bag {
  Container<T> m_items;

public:
  void add(T item) { m_items.push_back(std::move(item)); }
  std::size_t size() const { return m_items.size(); }
  const Container<T> &items() const { return m_items; }
};

// Detect whether a type is an instantiation of a given template
template <typename T, template <typename...> class Tmpl>
struct is_specialization_of : std::false_type {};
template <template <typename...> class Tmpl, typename... Args>
struct is_specialization_of<Tmpl<Args...>, Tmpl> : std::true_type {};

static_assert(is_specialization_of<std::vector<int>, std::vector>::value);
static_assert(!is_specialization_of<std::list<int>, std::vector>::value);
static_assert(
    is_specialization_of<std::tuple<int, char, bool>, std::tuple>::value);

// ============================================================================
// 6. CTAD - Class Template Argument Deduction + Deduction Guides
// ============================================================================

template <typename First, typename Second> struct Pair {
  First first;
  Second second;
};
// Aggregates get CTAD in C++20, but an explicit guide decays string literals
Pair(const char *, const char *) -> Pair<std::string, std::string>;

template <typename T> class Wrapper {
  T m_value;

public:
  explicit Wrapper(T value) : m_value(std::move(value)) {}
  const T &get() const { return m_value; }
};
// Guide: build Wrapper<std::string> from a string literal instead of const
// char*
Wrapper(const char *) -> Wrapper<std::string>;

// Guide from an iterator pair to the element type
template <typename T> struct Range {
  std::vector<T> data;
  template <typename It> Range(It b, It e) : data(b, e) {}
};
template <typename It>
Range(It, It) -> Range<typename std::iterator_traits<It>::value_type>;

// ============================================================================
// 7. VARIADIC TEMPLATES - Recursion vs Fold Expressions
// ============================================================================

// --- Classic C++11 recursion: base case + recursive case ---
void print_recursive() { std::cout << "\n"; }

template <typename T, typename... Rest>
void print_recursive(const T &first, const Rest &...rest) {
  std::cout << first;
  if constexpr (sizeof...(rest) > 0) // sizeof... gives pack size
    std::cout << ", ";
  print_recursive(rest...);
}

// --- C++17 fold expressions: no recursion needed ---
template <typename... Ts> auto sum(Ts... values) {
  return (values + ...); // unary right fold: v1 + (v2 + (v3 + ...))
}

template <typename... Ts> auto sum_or_zero(Ts... values) {
  return (0 + ... + values); // binary left fold: works with empty pack
}

template <typename... Ts> bool all_true(Ts... values) {
  return (... && values); // empty pack -> true
}

template <typename... Ts> void print_fold(const Ts &...args) {
  // Fold over comma operator with a separator trick
  std::size_t i = 0;
  ((std::cout << (i++ ? ", " : "") << args), ...);
  std::cout << "\n";
}

// Count how many arguments satisfy a predicate at compile time
template <typename... Ts>
constexpr std::size_t count_integrals = (0 + ... + std::is_integral_v<Ts>);
static_assert(count_integrals<int, double, char, std::string, long> == 3);

// Check that all types in a pack are the same
template <typename T, typename... Ts>
constexpr bool all_same_v = (std::is_same_v<T, Ts> && ...);
static_assert(all_same_v<int, int, int>);
static_assert(!all_same_v<int, int, double>);

// Constrained variadic: every argument must be integral
template <std::integral... Ts> constexpr auto product(Ts... values) {
  return (1 * ... * values);
}
static_assert(product(2, 3, 4) == 24);
static_assert(product() == 1);

// Pack expansion patterns: the pattern is repeated for each element
template <typename... Ts> auto make_squared_vector(Ts... values) {
  // `values * values` is the pattern, `...` expands it
  return std::vector<std::common_type_t<Ts...>>{(values * values)...};
}

// Call a function for each argument, collect results into a tuple
template <typename F, typename... Args>
auto map_to_tuple(F &&f, Args &&...args) {
  return std::make_tuple(f(std::forward<Args>(args))...);
}

// ============================================================================
// 8. PERFECT FORWARDING with Variadic Templates
// ============================================================================

struct Tracker {
  std::string name;
  Tracker(std::string n) : name(std::move(n)) {}
  Tracker(const Tracker &o) : name(o.name) { std::cout << "  [copy]\n"; }
  Tracker(Tracker &&o) noexcept : name(std::move(o.name)) {
    std::cout << "  [move]\n";
  }
};

// Our own make_unique: forwards any args to T's constructor
template <typename T, typename... Args>
std::unique_ptr<T> my_make_unique(Args &&...args) {
  return std::unique_ptr<T>(new T(std::forward<Args>(args)...));
}

// Distinguish lvalues and rvalues at call site
template <typename T> std::string_view value_category(T &&) {
  return std::is_lvalue_reference_v<T> ? "lvalue" : "rvalue";
}

// Generic wrapper that logs then forwards to any callable
template <typename F, typename... Args>
decltype(auto) invoke_logged(std::string_view label, F &&f, Args &&...args) {
  std::cout << "  calling " << label << " with " << sizeof...(Args)
            << " arg(s)\n";
  return std::forward<F>(f)(std::forward<Args>(args)...);
}

// ============================================================================
// 9. INDEX SEQUENCES - Iterating Over Tuples
// ============================================================================

template <typename Tuple, std::size_t... Is>
void print_tuple_impl(const Tuple &t, std::index_sequence<Is...>) {
  ((std::cout << (Is == 0 ? "" : ", ") << std::get<Is>(t)), ...);
}

template <typename... Ts> void print_tuple(const std::tuple<Ts...> &t) {
  std::cout << "(";
  print_tuple_impl(t, std::index_sequence_for<Ts...>{});
  std::cout << ")\n";
}

// Apply a function to each element of a tuple (like std::apply + fold)
template <typename Tuple, typename F> void for_each_in_tuple(Tuple &&t, F &&f) {
  std::apply([&](auto &&...elems) { (f(elems), ...); }, std::forward<Tuple>(t));
}

// Reverse a tuple using a computed index sequence
template <typename Tuple, std::size_t... Is>
auto reverse_tuple_impl(const Tuple &t, std::index_sequence<Is...>) {
  constexpr std::size_t N = sizeof...(Is);
  return std::make_tuple(std::get<N - 1 - Is>(t)...);
}
template <typename... Ts> auto reverse_tuple(const std::tuple<Ts...> &t) {
  return reverse_tuple_impl(t, std::index_sequence_for<Ts...>{});
}

// Lambda with explicit template parameter list (C++20) + index_sequence
template <std::size_t N> constexpr auto make_index_array() {
  return []<std::size_t... Is>(std::index_sequence<Is...>) {
    return std::array<std::size_t, N>{(Is * Is)...};
  }(std::make_index_sequence<N>{});
}
static_assert(make_index_array<5>() == std::array<std::size_t, 5>{0, 1, 4, 9, 16});

// ============================================================================
// 10. TYPE LISTS - Metaprogramming on Packs of Types
// ============================================================================

template <typename... Ts> struct TypeList {
  static constexpr std::size_t size = sizeof...(Ts);
};

// Front
template <typename List> struct Front;
template <typename T, typename... Ts> struct Front<TypeList<T, Ts...>> {
  using type = T;
};

// PushFront
template <typename List, typename T> struct PushFront;
template <typename... Ts, typename T> struct PushFront<TypeList<Ts...>, T> {
  using type = TypeList<T, Ts...>;
};

// Contains
template <typename List, typename T> struct Contains;
template <typename... Ts, typename T>
struct Contains<TypeList<Ts...>, T>
    : std::bool_constant<(std::is_same_v<Ts, T> || ...)> {};

// IndexOf (recursive)
template <typename List, typename T> struct IndexOf;
template <typename T, typename... Ts>
struct IndexOf<TypeList<T, Ts...>, T> : std::integral_constant<std::size_t, 0> {};
template <typename U, typename... Ts, typename T>
struct IndexOf<TypeList<U, Ts...>, T>
    : std::integral_constant<std::size_t, 1 + IndexOf<TypeList<Ts...>, T>::value> {
};

// Transform: apply a metafunction to every type
template <typename List, template <typename> class F> struct Transform;
template <typename... Ts, template <typename> class F>
struct Transform<TypeList<Ts...>, F> {
  using type = TypeList<typename F<Ts>::type...>;
};

// Filter: keep types matching a predicate (uses tuple_cat-like concatenation)
template <typename... Lists> struct Concat;
template <> struct Concat<> {
  using type = TypeList<>;
};
template <typename... Ts> struct Concat<TypeList<Ts...>> {
  using type = TypeList<Ts...>;
};
template <typename... As, typename... Bs, typename... Rest>
struct Concat<TypeList<As...>, TypeList<Bs...>, Rest...> {
  using type = typename Concat<TypeList<As..., Bs...>, Rest...>::type;
};

template <typename List, template <typename> class Pred> struct Filter;
template <typename... Ts, template <typename> class Pred>
struct Filter<TypeList<Ts...>, Pred> {
  using type = typename Concat<
      std::conditional_t<Pred<Ts>::value, TypeList<Ts>, TypeList<>>...>::type;
};

using MyTypes = TypeList<int, double, char, std::string>;
static_assert(MyTypes::size == 4);
static_assert(std::is_same_v<Front<MyTypes>::type, int>);
static_assert(std::is_same_v<PushFront<MyTypes, bool>::type,
                             TypeList<bool, int, double, char, std::string>>);
static_assert(Contains<MyTypes, char>::value);
static_assert(!Contains<MyTypes, float>::value);
static_assert(IndexOf<MyTypes, char>::value == 2);
static_assert(std::is_same_v<Transform<TypeList<int, char>, std::add_pointer>::type,
                             TypeList<int *, char *>>);
static_assert(std::is_same_v<Filter<MyTypes, std::is_arithmetic>::type,
                             TypeList<int, double, char>>);

// ============================================================================
// 11. VARIADIC CLASS TEMPLATES - Inheriting from a Pack
// ============================================================================

// The "overloaded" pattern: inherit operator() from every lambda
template <typename... Fs> struct Overloaded : Fs... {
  using Fs::operator()...; // pack expansion in using-declaration (C++17)
};

// A minimal recursive tuple to see how std::tuple works under the hood
template <typename... Ts> struct MiniTuple {};

template <typename Head, typename... Tail>
struct MiniTuple<Head, Tail...> : MiniTuple<Tail...> {
  Head value;
  constexpr MiniTuple(Head h, Tail... t)
      : MiniTuple<Tail...>(t...), value(h) {}
};

template <std::size_t I, typename Head, typename... Tail>
constexpr auto &mini_get(MiniTuple<Head, Tail...> &t) {
  if constexpr (I == 0)
    return t.value;
  else
    return mini_get<I - 1>(static_cast<MiniTuple<Tail...> &>(t));
}

constexpr int mini_tuple_test() {
  MiniTuple<int, char, double> t(1, 'a', 2.5);
  mini_get<0>(t) += 10;
  return mini_get<0>(t) + mini_get<1>(t); // 11 + 97
}
static_assert(mini_tuple_test() == 108);

// Mixins: compose behaviour from a pack of base classes
struct Printable {
  void print() const { std::cout << "  [Printable]\n"; }
};
struct Serializable {
  std::string serialize() const { return "  [Serializable]"; }
};
template <typename... Mixins> struct Entity : Mixins... {};

// ============================================================================
// 12. CLASS-TYPE NTTP (C++20) - Compile-Time Strings
// ============================================================================

template <std::size_t N> struct FixedString {
  char data[N]{};
  constexpr FixedString(const char (&str)[N]) {
    for (std::size_t i = 0; i < N; ++i)
      data[i] = str[i];
  }
  constexpr std::string_view view() const { return {data, N - 1}; }
};

// A string literal used as a template argument!
template <FixedString Name> struct NamedTag {
  static constexpr std::string_view name = Name.view();
};

static_assert(NamedTag<"hello">::name == "hello");
static_assert(!std::is_same_v<NamedTag<"a">, NamedTag<"b">>,
              "different strings -> different types");

// ============================================================================
// 13. if constexpr + DEDUCING THIS (C++23)
// ============================================================================

// Single function handling many kinds of types without overloads
template <typename T> std::string stringify(const T &value) {
  if constexpr (std::is_same_v<T, std::string>)
    return "\"" + value + "\"";
  else if constexpr (std::is_arithmetic_v<T>)
    return std::to_string(value);
  else if constexpr (requires { value.size(); })
    return "container(size=" + std::to_string(value.size()) + ")";
  else
    return "<?>";
}

// Deducing this: `self` is a template param, one function serves
// const/non-const/lvalue/rvalue - and replaces CRTP in many cases
struct Counter {
  int count = 0;

  template <typename Self> auto &&value(this Self &&self) {
    return std::forward<Self>(self).count;
  }

  // Chainable increment that preserves the derived type
  template <typename Self> Self &&increment(this Self &&self) {
    ++self.count;
    return std::forward<Self>(self);
  }
};

struct NamedCounter : Counter {
  std::string label = "nc";
};

// ============================================================================
// 14. TYPE TRAITS - Building Them Yourself and Using the Standard Ones
// ============================================================================
// (see kata_sfinae.cpp for the void_t detection idiom and enable_if)

namespace my {

// --- The foundation: a type that carries a compile-time value ---
template <typename T, T V> struct integral_constant {
  static constexpr T value = V;
  using value_type = T;
  using type = integral_constant;
  constexpr operator value_type() const { return value; }
};
template <bool B> using bool_constant = integral_constant<bool, B>;
using true_type = bool_constant<true>;
using false_type = bool_constant<false>;

// --- "Query" traits: answer a question via ::value ---
template <typename A, typename B> struct is_same : false_type {};
template <typename A> struct is_same<A, A> : true_type {};
template <typename A, typename B>
constexpr bool is_same_v = is_same<A, B>::value; // _v convention

template <typename T> struct is_pointer : false_type {};
template <typename T> struct is_pointer<T *> : true_type {};
template <typename T> struct is_pointer<T *const> : true_type {};

template <typename T> struct is_const : false_type {};
template <typename T> struct is_const<const T> : true_type {};

// --- "Transformation" traits: produce a new type via ::type ---
template <typename T> struct remove_reference {
  using type = T;
};
template <typename T> struct remove_reference<T &> {
  using type = T;
};
template <typename T> struct remove_reference<T &&> {
  using type = T;
};
template <typename T>
using remove_reference_t = typename remove_reference<T>::type; // _t convention

template <typename T> struct remove_const {
  using type = T;
};
template <typename T> struct remove_const<const T> {
  using type = T;
};

// Composing traits
template <typename T>
using remove_cref_t = typename remove_const<remove_reference_t<T>>::type;

// --- Compile-time if for types ---
template <bool B, typename T, typename F> struct conditional {
  using type = T;
};
template <typename T, typename F> struct conditional<false, T, F> {
  using type = F;
};
template <bool B, typename T, typename F>
using conditional_t = typename conditional<B, T, F>::type;

// --- Logical combinators (std::conjunction/disjunction/negation) ---
template <typename... Traits>
struct conjunction : bool_constant<(Traits::value && ...)> {};
template <typename Trait> struct negation : bool_constant<!Trait::value> {};

} // namespace my

static_assert(my::true_type::value && !my::false_type{});
static_assert(my::is_same_v<int, int> && !my::is_same_v<int, const int>);
static_assert(my::is_pointer<int *>::value && !my::is_pointer<int>::value);
static_assert(my::is_const<const int>::value);
static_assert(my::is_same_v<my::remove_reference_t<int &&>, int>);
static_assert(my::is_same_v<my::remove_cref_t<const std::string &>, std::string>);
static_assert(my::is_same_v<my::conditional_t<(sizeof(int) >= 4), int, long>, int>);
static_assert(my::conjunction<my::is_pointer<int *>, my::is_const<const int>>::value);
static_assert(my::negation<my::is_pointer<int>>::value);

// --- Tour of useful standard traits ---
// Type categories
static_assert(std::is_integral_v<char> && std::is_floating_point_v<float>);
static_assert(std::is_enum_v<std::byte> && std::is_class_v<std::string>);
static_assert(std::is_array_v<int[3]> && std::is_function_v<int(double)>);
// Type properties
static_assert(std::is_trivially_copyable_v<std::array<int, 4>>);
static_assert(!std::is_trivially_copyable_v<std::string>);
static_assert(std::is_signed_v<int> && std::is_unsigned_v<unsigned>);
static_assert(std::is_aggregate_v<Pair<int, int>>);
// Supported operations
static_assert(std::is_nothrow_move_constructible_v<Tracker>);
static_assert(!std::is_copy_constructible_v<std::unique_ptr<int>>);
static_assert(std::is_default_constructible_v<Counter>);
// Relationships
static_assert(std::is_base_of_v<Counter, NamedCounter>);
static_assert(std::is_convertible_v<NamedCounter *, Counter *>);
static_assert(std::is_invocable_r_v<int, decltype(&max_of<int>), int, int>);
// Transformations
static_assert(std::is_same_v<std::decay_t<const int (&)[3]>, const int *>);
static_assert(std::is_same_v<std::decay_t<int(double)>, int (*)(double)>);
static_assert(std::is_same_v<std::remove_cvref_t<const volatile int &>, int>);
static_assert(std::is_same_v<std::add_lvalue_reference_t<void>, void>);
static_assert(std::is_same_v<std::make_unsigned_t<int>, unsigned>);
static_assert(std::is_same_v<std::underlying_type_t<std::byte>, unsigned char>);
static_assert(std::is_same_v<std::common_type_t<int, long, short>, long>);
static_assert(std::is_same_v<std::invoke_result_t<decltype(stringify<int>), int>,
                             std::string>);
// Array helpers
static_assert(std::rank_v<int[2][3]> == 2 && std::extent_v<int[2][3], 1> == 3);

// --- Using traits: tag dispatch (pre-if-constexpr technique) ---
namespace detail {
template <typename T> std::string kind_impl(const T &, std::true_type) {
  return "trivially copyable -> memcpy OK";
}
template <typename T> std::string kind_impl(const T &, std::false_type) {
  return "non-trivial -> must use copy ctor";
}
} // namespace detail

template <typename T> std::string copy_strategy(const T &value) {
  // The trait *object* selects the overload
  return detail::kind_impl(value, std::is_trivially_copyable<T>{});
}

// --- Using traits: choosing a storage type at compile time ---
// Small trivially copyable types are passed by value, others by const&
template <typename T>
using param_t = std::conditional_t<
    (sizeof(T) <= 2 * sizeof(void *)) && std::is_trivially_copyable_v<T>, T,
    const T &>;
static_assert(std::is_same_v<param_t<int>, int>);
static_assert(std::is_same_v<param_t<std::string>, const std::string &>);

// --- Using traits: as building blocks for concepts ---
template <typename T>
concept Arithmetic = std::is_arithmetic_v<std::remove_cvref_t<T>>;

template <Arithmetic T> constexpr auto absolute(T v) {
  if constexpr (std::is_unsigned_v<T>)
    return v; // no branch needed for unsigned
  else
    return v < 0 ? -v : v;
}
static_assert(absolute(-5) == 5 && absolute(5u) == 5u);

// --- Trait that inspects a callable's signature (partial spec on fn types) ---
template <typename F> struct function_traits;
template <typename R, typename... Args> struct function_traits<R(Args...)> {
  using return_type = R;
  static constexpr std::size_t arity = sizeof...(Args);
  template <std::size_t I>
  using arg_t = std::tuple_element_t<I, std::tuple<Args...>>;
};
template <typename R, typename... Args>
struct function_traits<R (*)(Args...)> : function_traits<R(Args...)> {};
template <typename C, typename R, typename... Args>
struct function_traits<R (C::*)(Args...) const> : function_traits<R(Args...)> {
};
// Lambdas / functors: look at their operator()
template <typename F>
  requires requires { &F::operator(); }
struct function_traits<F> : function_traits<decltype(&F::operator())> {};

constexpr auto sample_lambda = [](int, const std::string &) { return 1.0; };
using LT = function_traits<decltype(sample_lambda)>;
static_assert(LT::arity == 2);
static_assert(std::is_same_v<LT::return_type, double>);
static_assert(std::is_same_v<LT::arg_t<1>, const std::string &>);
static_assert(function_traits<decltype(&max_of<int>)>::arity == 2);

// ============================================================================
// DEMONSTRATION
// ============================================================================

int main() {
  std::cout << "=== Templates Kata ===\n\n";

  std::cout << "--- 1. Function templates ---\n";
  std::cout << "max_of(3, 7) = " << max_of(3, 7) << "\n";
  std::cout << "max_of<double>(3, 7.5) = " << max_of<double>(3, 7.5) << "\n";
  std::cout << "max_mixed(3, 7.5) = " << max_mixed(3, 7.5) << "\n";
  std::cout << "max_of(\"apple\", \"pear\") = " << max_of("apple", "pear")
            << " (non-template overload)\n";
  std::cout << "convert<int>(3.99) = " << convert<int>(3.99) << "\n";

  std::cout << "\n--- 2. Class templates & NTTP ---\n";
  FixedStack<std::string, 2> names;
  std::cout << "push a: " << names.push("a") << ", push b: " << names.push("b")
            << ", push c: " << names.push("c") << " (full)\n";
  std::cout << "capacity = " << decltype(names)::capacity << "\n";

  std::cout << "\n--- 3. Specialization ---\n";
  std::cout << "TypeName<int*> = " << TypeName<int *>::value << "\n";
  std::cout << "TypeName<std::string> = " << TypeName<std::string>::value
            << "\n";
  std::cout << "describe(42) = " << describe(42)
            << ", describe(true) = " << describe(true) << "\n";

  std::cout << "\n--- 4. Alias & variable templates ---\n";
  Ptr<int> p = std::make_unique<int>(5);
  StringMap<int> scores{{"alice", 10}, {"bob", 7}};
  std::cout << "*p = " << *p << ", scores[1] = " << scores[1].first << ":"
            << scores[1].second << "\n";
  std::cout << "pi<float> = " << pi<float> << ", pi<int> = " << pi<int>
            << ", factorial<10> = " << factorial<10> << "\n";

  std::cout << "\n--- 5. Template template parameters ---\n";
  Bag<std::vector, int> vbag;
  Bag<std::deque, std::string> dbag;
  vbag.add(1);
  vbag.add(2);
  dbag.add("x");
  std::cout << "vector bag size = " << vbag.size()
            << ", deque bag size = " << dbag.size() << "\n";

  std::cout << "\n--- 6. CTAD ---\n";
  Pair pr{"key", "value"}; // -> Pair<std::string, std::string>
  Wrapper w("hello");      // -> Wrapper<std::string>
  std::list<double> src{1.5, 2.5};
  Range r(src.begin(), src.end()); // -> Range<double>
  static_assert(std::is_same_v<decltype(pr), Pair<std::string, std::string>>);
  static_assert(std::is_same_v<decltype(w), Wrapper<std::string>>);
  static_assert(std::is_same_v<decltype(r), Range<double>>);
  std::cout << "Pair: " << pr.first << "=" << pr.second
            << ", Wrapper length: " << w.get().size()
            << ", Range size: " << r.data.size() << "\n";

  std::cout << "\n--- 7. Variadic templates ---\n";
  std::cout << "print_recursive: ";
  print_recursive(1, 2.5, "three", 'c');
  std::cout << "print_fold:      ";
  print_fold(1, 2.5, "three", 'c');
  std::cout << "sum(1, 2, 3.5) = " << sum(1, 2, 3.5) << "\n";
  std::cout << "sum_or_zero() = " << sum_or_zero() << "\n";
  std::cout << "all_true(true, 1, 'x') = " << all_true(true, 1, 'x') << "\n";
  std::cout << "squared: ";
  for (auto v : make_squared_vector(1, 2, 3, 4))
    std::cout << v << " ";
  std::cout << "\n";
  auto lens = map_to_tuple([](std::string_view s) { return s.size(); }, "a",
                           "bb", "ccc");
  std::cout << "map_to_tuple lengths: ";
  print_tuple(lens);

  std::cout << "\n--- 8. Perfect forwarding ---\n";
  Tracker t{"tracked"};
  std::cout << "my_make_unique from lvalue:\n";
  auto u1 = my_make_unique<Tracker>(t);
  std::cout << "my_make_unique from rvalue:\n";
  auto u2 = my_make_unique<Tracker>(std::move(t));
  int x = 0;
  std::cout << "value_category(x) = " << value_category(x)
            << ", value_category(42) = " << value_category(42) << "\n";
  auto res = invoke_logged("add", [](int a, int b) { return a + b; }, 2, 3);
  std::cout << "  result = " << res << "\n";

  std::cout << "\n--- 9. Index sequences ---\n";
  auto tup = std::make_tuple(1, std::string("two"), 3.0);
  std::cout << "tuple:    ";
  print_tuple(tup);
  std::cout << "reversed: ";
  print_tuple(reverse_tuple(tup));
  std::cout << "for_each_in_tuple: ";
  for_each_in_tuple(tup, [](const auto &e) { std::cout << "[" << e << "]"; });
  std::cout << "\n";

  std::cout << "\n--- 10. Type lists ---\n";
  std::cout << "MyTypes size = " << MyTypes::size
            << ", index of char = " << IndexOf<MyTypes, char>::value << "\n";

  std::cout << "\n--- 11. Variadic class templates ---\n";
  auto visitor = Overloaded{
      [](int i) { return "int " + std::to_string(i); },
      [](double d) { return "double " + std::to_string(d); },
      [](const std::string &s) { return "string " + s; },
  };
  std::cout << visitor(1) << " | " << visitor(2.5) << " | "
            << visitor(std::string("hi")) << "\n";
  Entity<Printable, Serializable> e;
  e.print();
  std::cout << e.serialize() << "\n";

  std::cout << "\n--- 12. Class-type NTTP ---\n";
  std::cout << "NamedTag<\"sensor\">::name = " << NamedTag<"sensor">::name
            << "\n";

  std::cout << "\n--- 13. if constexpr & deducing this ---\n";
  std::cout << stringify(42) << ", " << stringify(std::string("s")) << ", "
            << stringify(std::vector<int>{1, 2, 3}) << ", "
            << stringify(Printable{}) << "\n";
  NamedCounter nc;
  // increment() returns NamedCounter&, so .label is still accessible
  std::cout << "chained: " << nc.increment().increment().label << " = "
            << nc.value() << "\n";
  const Counter cc{7};
  static_assert(std::is_same_v<decltype(cc.value()), const int &>);
  std::cout << "const counter value = " << cc.value() << "\n";

  std::cout << "\n--- 14. Type traits ---\n";
  std::cout << "copy_strategy(int):    " << copy_strategy(42) << "\n";
  std::cout << "copy_strategy(string): " << copy_strategy(std::string("s"))
            << "\n";
  std::cout << "absolute(-3.5) = " << absolute(-3.5) << "\n";
  std::cout << "sample_lambda arity = " << LT::arity << "\n";
  std::cout << std::boolalpha
            << "is_trivially_copyable<Tracker> = "
            << std::is_trivially_copyable_v<Tracker> << "\n"
            << std::noboolalpha;

  // ==========================================================================
  // EXERCISES - try implementing these yourself
  // ==========================================================================
  // 1. Write `template <typename... Ts> constexpr std::size_t max_sizeof`
  //    returning the largest sizeof among Ts (hint: fold with std::max or
  //    a ternary in a lambda).
  // 2. Implement `Reverse<TypeList<...>>` producing the reversed type list.
  // 3. Write `print_with(sep, args...)` that prints args separated by `sep`
  //    using a fold over the comma operator.
  // 4. Implement `tuple_transform(tuple, f)` returning a new tuple with f
  //    applied to every element (hint: std::apply or index_sequence).
  // 5. Write a variadic `make_array(args...)` that deduces
  //    std::array<std::common_type_t<Args...>, sizeof...(Args)>.
  // 6. Add a partial specialization `TypeName<std::map<K, V>>`.
  // 7. Make `FixedString` support concatenation via operator+ at compile time.
  // 8. Implement `my::decay_t<T>` (remove ref, then arrays -> pointer,
  //    functions -> function pointer, else remove cv) using my::conditional_t.
  // 9. Write `is_one_of<T, Ts...>` and `is_unique<Ts...>` traits.
  // 10. Extend function_traits for mutable lambdas (non-const operator()) and
  //     noexcept functions.

  return 0;
}
