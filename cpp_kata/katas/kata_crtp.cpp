// Kata: CRTP (Curiously Recurring Template Pattern) - Compact version
//
// BUILD REQUIREMENTS:
// - C++20 standard (std::integral concept, requires expression)
// - No special CMake args needed
// - No external dependencies
// - Compiler flags: -std=c++20 or higher
//
// IMPORTS:
// - <iostream>: Console output
// - <concepts>: std::integral concept, requires expressions (C++20)
//
// Concepts: Compile-time polymorphism, static dispatch, template inheritance,
// C++20/23 features

#include <concepts>
#include <iostream>

// Base class template for the Animal interface.
// It passes the 'Derived' class into itself so it can call child methods at
// compile time.
template <typename Derived> class Animal {
public:
  // Public method to speak. It casts itself to the child type to find
  // 'speak_impl'.
  void speak() { static_cast<Derived *>(this)->speak_impl(); }

  // Public method to get the name. It casts itself to the child type to find
  // 'name_impl'.
  void name() { static_cast<Derived *>(this)->name_impl(); }
};

// Dog inherits from Animal, passing 'Dog' as the template argument.
class Dog : public Animal<Dog> {
public:
  // This is called automatically when you invoke dog.speak()
  void speak_impl() { std::cout << "Woof!\n"; }

  // This is called automatically when you invoke dog.name()
  void name_impl() { std::cout << "I am a Dog\n"; }
};

// Cat inherits from Animal, passing 'Cat' as the template argument.
class Cat : public Animal<Cat> {
public:
  // This is called automatically when you invoke cat.speak()
  void speak_impl() { std::cout << "Meow!\n"; }

  // This is called automatically when you invoke cat.name()
  void name_impl() { std::cout << "I am a Cat\n"; }
};

// Base class template for a Shape interface.
// Uses CRTP to avoid the memory overhead of virtual functions.
template <typename Derived> class Shape {
public:
  // Grabs the child shape's specific area implementation at compile time.
  double area() { return static_cast<Derived *>(this)->area_impl(); }

  // Grabs the child shape's specific draw implementation at compile time.
  void draw() { static_cast<Derived *>(this)->draw_impl(); }
};

// Circle implementation using the Shape base template.
class Circle : public Shape<Circle> {
public:
  Circle(double r) : radius(r) {}

  // Child-specific calculation handled during compilation
  double area_impl() { return 3.14159 * radius * radius; }

  // Child-specific print statement handled during compilation
  void draw_impl() {
    std::cout << "Drawing circle with radius " << radius << "\n";
  }

private:
  double radius;
};

// Rectangle implementation using the Shape base template.
class Rectangle : public Shape<Rectangle> {
public:
  Rectangle(double w, double h) : width(w), height(h) {}

  // Child-specific calculation handled during compilation
  double area_impl() { return width * height; }

  // Child-specific print statement handled during compilation
  void draw_impl() {
    std::cout << "Drawing rectangle " << width << "x" << height << "\n";
  }

private:
  double width, height;
};

// C++20 Concept to enforce constraints.
// This checks if a class has a const 'area()' method that returns a double.
template <typename T>
concept HasArea = requires(const T t) {
  { t.area() } -> std::convertible_to<double>;
};

// Advanced Shape base class that supports const-safety.
// It showcases how a base class method ('info') can call other CRTP methods.
template <typename Derived> class AdvancedShape {
public:
  // Const-safe cast to invoke the child's perimeter implementation.
  double perimeter() const {
    return static_cast<const Derived *>(this)->perimeter_impl();
  }

  // Print helper that bundles calls to both the child method (area) and local
  // method (perimeter).
  void info() const {
    // Calls the public 'area()' method straight from the Derived child class
    std::cout << "Area: " << static_cast<const Derived *>(this)->area() << "\n";
    // Calls the local static polymorphic perimeter method
    std::cout << "Perimeter: " << perimeter() << "\n";
  }
};

// Advanced Circle that inherits from the const-safe AdvancedShape template.
class AdvancedCircle : public AdvancedShape<AdvancedCircle> {
public:
  AdvancedCircle(double r) : radius(r) {}

  // Public method that satisfies the 'HasArea' concept requirement
  double area() const { return 3.14159 * radius * radius; }

  // Implementation method called by the base class perimeter() method
  double perimeter_impl() const { return 2 * 3.14159 * radius; }

private:
  double radius;
};

// Safety check at compile time.
// If AdvancedCircle fails to meet the HasArea requirements, compilation halts
// here.
static_assert(HasArea<AdvancedCircle>, "AdvancedCircle must have area method");

int main() {
  std::cout << "=== CRTP Kata ===\n\n";

  // 1. Basic Dispatch: Animal Example
  Dog dog;
  Cat cat;

  dog.name();  // Direct compile-time call to Dog::name_impl
  dog.speak(); // Direct compile-time call to Dog::speak_impl

  cat.name();  // Direct compile-time call to Cat::name_impl
  cat.speak(); // Direct compile-time call to Cat::speak_impl

  // 2. Value Dispatch: Standard Shape Example
  Circle circle(5.0);
  Rectangle rect(4.0, 6.0);

  circle.draw();
  std::cout << "Circle area: " << circle.area() << "\n";

  rect.draw();
  std::cout << "Rectangle area: " << rect.area() << "\n";

  // 3. Const-Safe Dispatch: Advanced Concepts Example
  std::cout << "\n=== CRTP with Concepts ===\n";
  AdvancedCircle adv_circle(3.0);
  adv_circle.info(); // Runs the compound static methods inside the base class
                     // smoothly

  return 0;
}
