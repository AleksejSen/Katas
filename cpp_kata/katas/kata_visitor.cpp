// Kata: Visitor Pattern - Compact version
// Concepts: Double dispatch, separating operations from object structure, C++20/23 features

#include <iostream>
#include <memory>
#include <vector>
#include <variant>
#include <functional>
#include <utility>
#include <type_traits>

// Forward declarations
class Circle;
class Rectangle;

// Traditional Visitor interface
class Visitor {
public:
    virtual void visit(Circle& circle) = 0;
    virtual void visit(Rectangle& rectangle) = 0;
    virtual ~Visitor() = default;
};

// Element base class
class Shape {
public:
    virtual void accept(Visitor& visitor) = 0;
    virtual ~Shape() = default;
};

// Concrete elements
class Circle : public Shape {
public:
    Circle(double r) : radius(r) {}
    
    void accept(Visitor& visitor) override {
        visitor.visit(*this);
    }
    
    double get_radius() const { return radius; }
    
private:
    double radius;
};

class Rectangle : public Shape {
public:
    Rectangle(double w, double h) : width(w), height(h) {}
    
    void accept(Visitor& visitor) override {
        visitor.visit(*this);
    }
    
    double get_width() const { return width; }
    double get_height() const { return height; }
    
private:
    double width, height;
};

// Concrete visitors
class AreaVisitor : public Visitor {
public:
    void visit(Circle& circle) override {
        double area = 3.14159 * circle.get_radius() * circle.get_radius();
        std::cout << "Circle area: " << area << "\n";
    }
    
    void visit(Rectangle& rectangle) override {
        double area = rectangle.get_width() * rectangle.get_height();
        std::cout << "Rectangle area: " << area << "\n";
    }
};

class DrawVisitor : public Visitor {
public:
    void visit(Circle& circle) override {
        std::cout << "Drawing circle with radius " << circle.get_radius() << "\n";
    }
    
    void visit(Rectangle& rectangle) override {
        std::cout << "Drawing rectangle " << rectangle.get_width() 
                  << "x" << rectangle.get_height() << "\n";
    }
};

// Modern C++20/23 std::variant approach

struct ModernCircle {
    double radius;
};

struct ModernRectangle {
    double width, height;
};

using ShapeVariant = std::variant<ModernCircle, ModernRectangle>;

class ModernVisitor {
public:
    void operator()(const ModernCircle& circle) {
        double area = 3.14159 * circle.radius * circle.radius;
        std::cout << "Modern Circle area: " << area << "\n";
    }
    
    void operator()(const ModernRectangle& rect) {
        double area = rect.width * rect.height;
        std::cout << "Modern Rectangle area: " << area << "\n";
    }
};

int main() {
    std::cout << "=== Visitor Pattern Kata ===\n\n";
    
    // Traditional visitor pattern
    std::cout << "=== Traditional Visitor ===\n";
    std::vector<std::unique_ptr<Shape>> shapes;
    shapes.push_back(std::make_unique<Circle>(5.0));
    shapes.push_back(std::make_unique<Rectangle>(4.0, 6.0));
    
    AreaVisitor area_visitor;
    for (auto& shape : shapes) {
        shape->accept(area_visitor);
    }
    
    DrawVisitor draw_visitor;
    for (auto& shape : shapes) {
        shape->accept(draw_visitor);
    }
    
    // Modern C++20/23 std::variant approach
    std::cout << "\n=== Modern std::variant Visitor ===\n";
    std::vector<ShapeVariant> modern_shapes;
    modern_shapes.emplace_back(ModernCircle{3.0});
    modern_shapes.emplace_back(ModernRectangle{2.0, 4.0});
    
    ModernVisitor modern_visitor;
    for (const auto& shape : modern_shapes) {
        std::visit(modern_visitor, shape);
    }
    
    // Modern functional visitor with lambdas
    std::cout << "\n=== Functional Visitor ===\n";
    auto functional_visitor = [](auto&& shape) {
        std::visit([](auto&& s) {
            using T = std::decay_t<decltype(s)>;
            if constexpr (std::is_same_v<T, ModernCircle>) {
                std::cout << "Functional Circle: radius=" << s.radius << "\n";
            } else if constexpr (std::is_same_v<T, ModernRectangle>) {
                std::cout << "Functional Rectangle: " << s.width << "x" << s.height << "\n";
            }
        }, shape);
    };
    
    for (const auto& shape : modern_shapes) {
        functional_visitor(shape);
    }
    
    return 0;
}