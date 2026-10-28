// Kata: Concepts - C++20 Concepts for Compile-Time Polymorphism
// Concepts: Type constraints, compile-time polymorphism, requires clauses
// Compile: g++ -std=c++23 kata_concepts.cpp -o kata_concepts

#include <concepts>
#include <iostream>
#include <memory>
#include <string>
#include <type_traits>
#include <vector>

// ============================================================================
// BASIC CONCEPTS - Type Constraints
// ============================================================================

// Simple concept for numeric types
template <typename T>
concept Numeric = std::integral<T> || std::floating_point<T>;

// Testing 'Numeric' concept
static_assert(Numeric<int>, "int must be Numeric");
static_assert(Numeric<double>, "double must be Numeric");
static_assert(Numeric<char>, "char is an integral type, so it must be Numeric");
static_assert(!Numeric<std::string>, "std::string must NOT be Numeric");
static_assert(!Numeric<std::vector<int>>, "std::vector must NOT be Numeric");

// Concept for container-like types
template <typename T>
concept Container = requires(T t) {
  typename T::value_type;
  { t.size() } -> std::convertible_to<std::size_t>;
  { t.begin() } -> std::input_iterator;
  { t.end() } -> std::input_iterator;
};

// Testing 'Container' concept
static_assert(Container<std::vector<int>>, "std::vector satisfies Container");
static_assert(Container<std::string>, "std::string satisfies Container");
static_assert(!Container<int>, "Primitive int must NOT satisfy Container");

struct DummyNoSize {
  using value_type = int;
  int *begin();
  int *end();
  // Missing: size()
};
static_assert(!Container<DummyNoSize>,
              "Structures missing size() must fail Container constraint");

// Concept for types that support addition
template <typename T>
concept Addable = requires(T a, T b) {
  { a + b } -> std::convertible_to<T>;
};

// Testing 'Addable' concept
static_assert(Addable<int>, "ints are addable");
static_assert(Addable<std::string>, "std::strings are addable (concatenation)");
static_assert(!Addable<std::vector<int>>,
              "std::vector lacks operator+ and must fail Addable");

// ============================================================================
// COMPILE-TIME POLYMORPHISM - Generic Functions with Concepts
// ============================================================================

// Generic function with concept constraint (requires clause syntax)
template <typename T>
  requires Numeric<T>
T add(T a, T b) {
  return a + b;
}

// Alternative syntax: shorthand concept constraint
template <Numeric T> T multiply(T a, T b) { return a * b; }

// Container processing with concept
template <Container C> void print_container(const C &container) {
  for (const auto &item : container) {
    std::cout << item << " ";
  }
  std::cout << "\n";
}

// Function with multiple concept requirements
template <typename T>
  requires Addable<T> && std::copyable<T>
T multiply_add(T a, T b, T c) {
  return (a + b) * c;
}

// ============================================================================
// ADVANCED CONCEPT: AdvancedGraphic - Interface with Associated Types
// ============================================================================

// This concept demonstrates:
// 1. Associated nested types (id_type)
// 2. Multiple method requirements
// 3. Const-correctness
// 4. Precise return type constraints
// 5. Complex compile-time polymorphism

template <typename T>
concept AdvancedGraphic =
    requires(T object, const T const_object, int x, int y, std::string label) {
      // 1. Enforce an Associated Nested Type
      // The class must define an internal ID type
      typename T::id_type;

      // 2. No arguments, returns exactly void
      { object.render() } -> std::same_as<void>;

      // 3. Takes arguments, returns something convertible to bool
      { object.move_to(x, y) } -> std::convertible_to<bool>;

      // 4. Enforces const-correctness and yields the nested associated type
      { const_object.get_identifier() } -> std::same_as<typename T::id_type>;

      // 5. Takes a string argument, returns exactly void
      { object.set_label(label) } -> std::same_as<void>;

      // 6. Check for a bounding box method
      { object.get_bounds() } -> std::convertible_to<std::pair<int, int>>;
    };

// ============================================================================
// CONCRETE IMPLEMENTATIONS - Compile-Time Polymorphism in Action
// ============================================================================

// Widget: A simple UI element that satisfies AdvancedGraphic
class Widget {
public:
  // Expose the required nested type alias
  using id_type = std::string;

private:
  int m_x = 0, m_y = 0;
  id_type m_id;
  std::string m_label = "None";
  int m_width = 100, m_height = 50;

public:
  Widget(id_type id) : m_id(id) {}

  void render() {
    std::cout << "[Widget " << m_id << " (" << m_label << ")] "
              << "Rendered at Position (" << m_x << ", " << m_y << ") "
              << "Size: " << m_width << "x" << m_height << "\n";
  }

  bool move_to(int x, int y) {
    m_x = x;
    m_y = y;
    return true;
  }

  id_type get_identifier() const { return m_id; }

  void set_label(std::string label) { m_label = label; }

  std::pair<int, int> get_bounds() const { return {m_width, m_height}; }

  // Friend function for stream output
  friend std::ostream &operator<<(std::ostream &os, const Widget &w) {
    os << "Widget[" << w.m_id << "]";
    return os;
  }
};

// Sprite: A game sprite that also satisfies AdvancedGraphic
class Sprite {
public:
  using id_type = int;

private:
  int m_x = 0, m_y = 0;
  id_type m_id;
  std::string m_label = "None";
  int m_width = 32, m_height = 32;

public:
  Sprite(id_type id) : m_id(id) {}

  void render() {
    std::cout << "[Sprite ID:" << m_id << " (" << m_label << ")] "
              << "Rendered at Position (" << m_x << ", " << m_y << ") "
              << "Size: " << m_width << "x" << m_height << "\n";
  }

  bool move_to(int x, int y) {
    m_x = x;
    m_y = y;
    return true;
  }

  id_type get_identifier() const { return m_id; }

  void set_label(std::string label) { m_label = label; }

  std::pair<int, int> get_bounds() const { return {m_width, m_height}; }

  // Friend function for stream output
  friend std::ostream &operator<<(std::ostream &os, const Sprite &s) {
    os << "Sprite[" << s.m_id << "]";
    return os;
  }
};

// BadWidget: Intentionally malformed to show concept failures
class BadWidget {
public:
  // MISSING: 'using id_type = ...' will break step 1 of AdvancedGraphic
  void render() {}
  void move_to(int, int) {}
  std::string get_identifier() { return "bad_id"; } // MISSING: 'const'
  void set_label(std::string) {}
  // MISSING: get_bounds() method
};

// ============================================================================
// COMPILE-TIME VALIDATION - Static Assertions
// ============================================================================

static_assert(AdvancedGraphic<Widget>,
              "Widget should perfectly satisfy AdvancedGraphic!");
static_assert(AdvancedGraphic<Sprite>,
              "Sprite should perfectly satisfy AdvancedGraphic!");
static_assert(!AdvancedGraphic<BadWidget>,
              "BadWidget must fail AdvancedGraphic compilation gate");
static_assert(!AdvancedGraphic<int>,
              "Primitive data type int must fail AdvancedGraphic");

// ============================================================================
// GENERIC FUNCTIONS - Compile-Time Polymorphism Examples
// ============================================================================

// Function constrained by the multi-method concept
// This works with ANY type that satisfies AdvancedGraphic
void update_and_draw(AdvancedGraphic auto &element) {
  std::cout << "Initializing element: " << element.get_identifier() << "\n";
  element.set_label("Active UI");
  if (element.move_to(100, 200)) {
    element.render();
  }
  auto bounds = element.get_bounds();
  std::cout << "  Bounds: " << bounds.first << "x" << bounds.second << "\n";
}

// Example of overloading based on concepts
void process_graphic(AdvancedGraphic auto &graphic) {
  std::cout << "Processing AdvancedGraphic: " << graphic.get_identifier()
            << "\n";
}

void process_graphic(Numeric auto num) {
  std::cout << "Processing Numeric: " << num << "\n";
}

// ============================================================================
// CONCEPT COMPOSITION - Building Complex Constraints
// ============================================================================

// Concept for pointer-like types
template <typename T>
concept Pointer = std::is_pointer_v<T> || requires(T t) {
  { *t } -> std::same_as<typename std::remove_reference<decltype(*t)>::type &>;
  {
    t.operator->()
  } -> std::same_as<typename std::remove_reference<decltype(*t)>::type *>;
};

// Concept for smart pointers (combines Pointer with dereference capability)
template <typename T>
concept SmartPointer = Pointer<T> && requires(T t) {
  typename T::element_type;
  { t.get() } -> std::convertible_to<typename T::element_type *>;
};

static_assert(Pointer<int *>);
static_assert(SmartPointer<std::unique_ptr<int>>);
static_assert(SmartPointer<std::shared_ptr<int>>);
static_assert(!SmartPointer<int *>);

// ============================================================================
// DEMONSTRATION
// ============================================================================

int main() {
  std::cout << "=== Concepts Kata - Compile-Time Polymorphism ===\n\n";

  // Basic concepts demonstration
  std::cout << "=== Basic Concepts ===\n";

  // Numeric concept
  std::cout << "add(3, 4) = " << add(3, 4) << "\n";
  std::cout << "add(3.5, 2.5) = " << add(3.5, 2.5) << "\n";
  std::cout << "multiply(5, 6) = " << multiply(5, 6) << "\n";

  // Container concept
  std::vector<int> numbers = {1, 2, 3, 4, 5};
  std::cout << "Container: ";
  print_container(numbers);

  // Addable concept
  std::cout << "multiply_add(2, 3, 4) = " << multiply_add(2, 3, 4) << "\n";

  // AdvancedGraphic concept - Compile-Time Polymorphism
  std::cout << "\n=== AdvancedGraphic - Compile-Time Polymorphism ===\n";

  // Both Widget and Sprite satisfy the same concept
  // This is compile-time polymorphism - the same function works with different
  // types
  Widget my_button("btn_01");
  Sprite my_sprite(42);

  std::cout << "Processing Widget:\n";
  update_and_draw(my_button);

  std::cout << "\nProcessing Sprite:\n";
  update_and_draw(my_sprite);

  // Overloading based on concepts
  std::cout << "\n=== Concept-Based Overloading ===\n";
  process_graphic(my_button); // Uses AdvancedGraphic overload
  process_graphic(42);        // Uses Numeric overload

  // Using concepts with templates
  std::cout << "\n=== Concept-Based Templates ===\n";
  std::vector<Widget> widgets = {Widget("btn_01"), Widget("btn_02"),
                                 Widget("btn_03")};

  std::cout << "Widget container: ";
  print_container(widgets); // Works because vector is a Container

  // Compile-time error demonstration (commented out)
  // Uncomment to see compile-time error messages
  // add("hello", "world");  // Error: const char* is not Numeric
  // print_container(42);    // Error: int is not a Container

  std::cout << "\n=== Concepts Enable Better Error Messages ===\n";
  std::cout << "Try uncommenting the error lines above to see clear error "
               "messages!\n";

  return 0;
}
