// Kata: Observer Pattern - Compact version
//
// BUILD REQUIREMENTS:
// - C++23 standard (std::move_only_function); C++20 for std::erase_if
// - C++11 minimum for std::function, std::shared_ptr, std::weak_ptr
// - No special CMake args needed
// - No external dependencies
// - Compiler flags: -std=c++23
//
// IMPORTS:
// - <iostream>: Console output
// - <vector>: Store observers/callbacks
// - <functional>: std::function for type-erased callbacks
// - <string>: Message passing
// - <memory>: std::shared_ptr, std::weak_ptr for non-owning observer references
//
// Concepts: Observer pattern, event handling, weak_ptr, std::function, std::move_only_function

#include <iostream>
#include <vector>
#include <functional>
#include <string>
#include <memory>

// Observer interface
class Observer {
public:
    virtual void update(const std::string& message) = 0;
    virtual ~Observer() = default;
};

// Subject (Observable) holding non-owning weak_ptrs: it doesn't keep observers alive
class Subject {
public:
    void attach(const std::shared_ptr<Observer>& observer) {
        observers_.push_back(observer);
    }
    
    void detach(const std::shared_ptr<Observer>& observer) {
        std::erase_if(observers_, [&](const std::weak_ptr<Observer>& w) {
            auto sp = w.lock();
            return !sp || sp == observer;
        });
    }
    
    void notify(const std::string& message) {
        std::erase_if(observers_, [](const auto& w) { return w.expired(); });  // prune dead
        for (const auto& weak : observers_) {
            if (auto observer = weak.lock()) observer->update(message);
        }
    }
    
private:
    std::vector<std::weak_ptr<Observer>> observers_;
};

// Concrete observers
class EmailObserver : public Observer {
public:
    void update(const std::string& message) override {
        std::cout << "Email: Sending notification - " << message << "\n";
    }
};

class SMSObserver : public Observer {
public:
    void update(const std::string& message) override {
        std::cout << "SMS: Sending notification - " << message << "\n";
    }
};

class LogObserver : public Observer {
public:
    void update(const std::string& message) override {
        std::cout << "Log: Recording - " << message << "\n";
    }
};

// Modern C++ version with function callbacks
class ModernSubject {
public:
    using Callback = std::function<void(const std::string&)>;
    
    void attach(Callback callback) {
        callbacks_.push_back(std::move(callback));
    }
    
    void notify(const std::string& message) {
        for (const auto& callback : callbacks_) {
            callback(message);
        }
    }
    
private:
    std::vector<Callback> callbacks_;
};

// Event-based observer with C++23 std::move_only_function
class EventSubject {
public:
    // move-only: can hold non-copyable callables (e.g. lambdas capturing unique_ptr)
    using EventHandler = std::move_only_function<void(const std::string&)>;
    
    void subscribe(EventHandler handler) {
        handlers_.push_back(std::move(handler));
    }
    
    void emit(const std::string& event) {
        for (auto& handler : handlers_) {  // non-const: operator() isn't const-qualified
            handler(event);
        }
    }
    
private:
    std::vector<EventHandler> handlers_;
};

int main() {
    std::cout << "=== Observer Pattern Kata ===\n\n";
    
    // Traditional observer pattern with smart pointers
    std::cout << "=== Traditional Observer with Smart Pointers ===\n";
    Subject subject;
    
    auto email = std::make_shared<EmailObserver>();
    auto sms = std::make_shared<SMSObserver>();
    auto log = std::make_shared<LogObserver>();
    
    subject.attach(email);
    subject.attach(sms);
    subject.attach(log);
    
    subject.notify("System started");
    subject.notify("Update available");
    
    subject.detach(sms);
    subject.notify("SMS observer detached");
    
    log.reset();  // last owner gone: Subject's weak_ptr expires, no longer notified
    subject.notify("Log observer destroyed");
    
    // Modern C++ version with lambdas
    std::cout << "\n=== Modern Observer with Lambdas ===\n";
    ModernSubject modern_subject;
    
    modern_subject.attach([](const std::string& msg) {
        std::cout << "Lambda callback 1: " << msg << "\n";
    });
    
    modern_subject.attach([](const std::string& msg) {
        std::cout << "Lambda callback 2: " << msg << "\n";
    });
    
    modern_subject.notify("Modern notification");
    
    // Event-based observer
    std::cout << "\n=== Event-based Observer ===\n";
    EventSubject event_subject;
    
    event_subject.subscribe([](const std::string& event) {
        std::cout << "Event handler 1: " << event << "\n";
    });
    
    event_subject.subscribe([prefix = std::make_unique<std::string>("Event handler 2")](const std::string& event) {
        std::cout << *prefix << ": " << event << "\n";  // unique_ptr capture: needs move_only_function
    });
    
    event_subject.emit("User logged in");
    event_subject.emit("Data updated");
    
    return 0;
}