// Kata: Factory Pattern - Compact version
// Concepts: Object creation, encapsulation, loose coupling, C++20/23 features

#include <iostream>
#include <memory>
#include <string>
#include <unordered_map>
#include <functional>

// Product interface
class Shape {
public:
    virtual void draw() = 0;
    virtual ~Shape() = default;
};

// Concrete products
class Circle : public Shape {
public:
    void draw() override { std::cout << "Drawing Circle\n"; }
};

class Rectangle : public Shape {
public:
    void draw() override { std::cout << "Drawing Rectangle\n"; }
};

class Triangle : public Shape {
public:
    void draw() override { std::cout << "Drawing Triangle\n"; }
};

// Simple Factory
class SimpleFactory {
public:
    static std::unique_ptr<Shape> create_shape(const std::string& type) {
        if (type == "circle") return std::make_unique<Circle>();
        if (type == "rectangle") return std::make_unique<Rectangle>();
        if (type == "triangle") return std::make_unique<Triangle>();
        return nullptr;
    }
};

// Factory Method
class ShapeFactory {
public:
    virtual std::unique_ptr<Shape> create() = 0;
    virtual ~ShapeFactory() = default;
};

class CircleFactory : public ShapeFactory {
public:
    std::unique_ptr<Shape> create() override {
        return std::make_unique<Circle>();
    }
};

class RectangleFactory : public ShapeFactory {
public:
    std::unique_ptr<Shape> create() override {
        return std::make_unique<Rectangle>();
    }
};

// Abstract Factory: creates a *family* of related products (Button + Checkbox per theme)
struct Button   { virtual void render() = 0; virtual ~Button() = default; };
struct Checkbox { virtual void render() = 0; virtual ~Checkbox() = default; };

struct ModernButton   : Button   { void render() override { std::cout << "Modern flat button\n"; } };
struct ModernCheckbox : Checkbox { void render() override { std::cout << "Modern toggle switch\n"; } };
struct ClassicButton   : Button   { void render() override { std::cout << "Classic 3D button\n"; } };
struct ClassicCheckbox : Checkbox { void render() override { std::cout << "Classic square checkbox\n"; } };

class UIFactory {
public:
    virtual std::unique_ptr<Button> create_button() = 0;
    virtual std::unique_ptr<Checkbox> create_checkbox() = 0;
    virtual ~UIFactory() = default;
};

class ModernUIFactory : public UIFactory {
public:
    std::unique_ptr<Button> create_button() override { return std::make_unique<ModernButton>(); }
    std::unique_ptr<Checkbox> create_checkbox() override { return std::make_unique<ModernCheckbox>(); }
};

class ClassicUIFactory : public UIFactory {
public:
    std::unique_ptr<Button> create_button() override { return std::make_unique<ClassicButton>(); }
    std::unique_ptr<Checkbox> create_checkbox() override { return std::make_unique<ClassicCheckbox>(); }
};

// Client code depends only on UIFactory, so products of one theme are never mixed
void render_ui(UIFactory& factory) {
    factory.create_button()->render();
    factory.create_checkbox()->render();
}

// Registry Factory (C++17 inline static member + std::function)
class RegistryFactory {
public:
    using Creator = std::function<std::unique_ptr<Shape>()>;
    
    static void register_shape(const std::string& name, Creator creator) {
        registry_[name] = std::move(creator);
    }
    
    static std::unique_ptr<Shape> create(const std::string& name) {
        auto it = registry_.find(name);
        if (it != registry_.end()) {
            return it->second();
        }
        return nullptr;
    }
    
private:
    static inline std::unordered_map<std::string, Creator> registry_;
};

int main() {
    std::cout << "=== Factory Pattern Kata ===\n\n";
    
    // Simple Factory
    std::cout << "Simple Factory:\n";
    auto circle = SimpleFactory::create_shape("circle");
    auto rectangle = SimpleFactory::create_shape("rectangle");
    
    if (circle) circle->draw();
    if (rectangle) rectangle->draw();
    
    // Factory Method
    std::cout << "\nFactory Method:\n";
    CircleFactory circle_factory;
    RectangleFactory rect_factory;
    
    auto shape1 = circle_factory.create();
    auto shape2 = rect_factory.create();
    
    shape1->draw();
    shape2->draw();
    
    // Abstract Factory
    std::cout << "\nAbstract Factory:\n";
    ModernUIFactory modern_factory;
    ClassicUIFactory classic_factory;
    
    render_ui(modern_factory);
    render_ui(classic_factory);
    
    // Registry Factory
    std::cout << "\nRegistry Factory:\n";
    RegistryFactory::register_shape("circle", []() { return std::make_unique<Circle>(); });
    RegistryFactory::register_shape("rectangle", []() { return std::make_unique<Rectangle>(); });
    
    auto reg_circle = RegistryFactory::create("circle");
    auto reg_rectangle = RegistryFactory::create("rectangle");
    
    if (reg_circle) reg_circle->draw();
    if (reg_rectangle) reg_rectangle->draw();
    
    // Unknown name: create() returns nullptr, which callers must handle
    if (auto unknown = RegistryFactory::create("hexagon")) unknown->draw();
    else std::cout << "Unknown shape 'hexagon': not registered\n";
    
    return 0;
}