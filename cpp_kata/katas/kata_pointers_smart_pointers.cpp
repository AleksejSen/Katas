// Kata: Pointers and Smart Pointers - Compact version
// Concepts: raw pointers, unique_ptr, shared_ptr, weak_ptr, std::out_ptr (C++23)

#include <iostream>
#include <memory>

// Fake C API for the std::out_ptr demo: allocates via an output parameter
int c_create(int** out) { *out = new int(500); return 0; }
void c_destroy(int* p) { delete p; }

int main() {
    // Raw pointers (for observation only)
    int value = 42;
    int* raw_ptr = &value;
    std::cout << "Raw pointer: " << *raw_ptr << "\n";
    
    // Unique pointer (exclusive ownership)
    std::unique_ptr<int> unique = std::make_unique<int>(200);
    std::cout << "Unique ptr: " << *unique << "\n";
    
    // Move semantics with unique_ptr
    std::unique_ptr<int> unique2 = std::move(unique);
    // unique is now nullptr
    std::cout << "After move - unique2: " << *unique2 << "\n";
    std::cout << "unique is null: " << (unique == nullptr) << "\n";
    
    // Shared pointer (shared ownership)
    std::shared_ptr<int> shared1 = std::make_shared<int>(300);
    std::shared_ptr<int> shared2 = shared1; // Both point to same data
    std::cout << "Shared ptr: " << *shared1 << ", ref count: " << shared1.use_count() << "\n";
    
    // Weak pointer (non-owning reference)
    std::weak_ptr<int> weak = shared1;
    std::cout << "Weak ptr expired: " << weak.expired() << "\n";
    
    if (auto locked = weak.lock()) {
        std::cout << "Weak ptr locked value: " << *locked << "\n";
    }
    
    // std::shared_ptr with custom deleter
    auto custom_deleter = [](int* p) {
        std::cout << "Custom deleter called for value: " << *p << "\n";
        delete p;
    };
    std::shared_ptr<int> custom_shared(new int(400), custom_deleter);
    std::cout << "Custom shared ptr: " << *custom_shared << "\n";
    
    // Smart pointer with custom object
    struct Resource {
        Resource(int id) : id_(id) { std::cout << "Resource " << id_ << " created\n"; }
        ~Resource() { std::cout << "Resource " << id_ << " destroyed\n"; }
        void use() { std::cout << "Using resource " << id_ << "\n"; }
        int id_;
    };
    
    auto resource = std::make_unique<Resource>(1);
    resource->use();
    // Automatically destroyed when going out of scope
    
    // std::shared_ptr with aliasing constructor
    auto resource_shared = std::make_shared<Resource>(2);
    std::shared_ptr<int> id_alias(resource_shared, &resource_shared->id_);
    std::cout << "Alias to resource id: " << *id_alias << "\n";
    std::cout << "Resource ref count: " << resource_shared.use_count() << "\n";
    
    // std::allocate_shared: like make_shared (single allocation for object +
    // control block), but uses the given custom allocator instead of new
    auto allocated_resource = std::allocate_shared<Resource>(std::allocator<Resource>(), 3);
    allocated_resource->use();
    
    // std::out_ptr (C++23): adapts a smart pointer to a C-style T** output
    // parameter; at the end of the full-expression the temporary adapter
    // calls c_owned.reset(raw), so the C-allocated int is owned immediately
    std::unique_ptr<int, decltype(&c_destroy)> c_owned(nullptr, c_destroy);
    c_create(std::out_ptr(c_owned));
    std::cout << "out_ptr-owned value: " << *c_owned << "\n";
    
    return 0;
}