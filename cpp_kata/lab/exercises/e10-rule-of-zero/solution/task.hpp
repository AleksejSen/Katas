// e10: the rule of zero, three and five. All tasks are in this file.
// Do not change the public interface.
#pragma once

#include <memory>
#include <numbers>
#include <string>
#include <utility>
#include <vector>

#include "conn.hpp"
#include "kata_counted.hpp"

// [task 1] Person needs no special member functions. Use the rule of zero.
class Person {
public:
    Person(std::string name, std::string email) : name_(std::move(name)), email_(std::move(email)) {}

    const std::string& name() const { return name_; }
    const std::string& email() const { return email_; }
    void set_email(std::string e) { email_ = std::move(e); }

    kata::Counted counter{};   // counts the copies and moves of a Person

private:
    std::string name_;
    std::string email_;
};

// [task 2] Replace the raw pointer with a std::vector<int>. Then remove all
//          special member functions (the rule of zero).
class Image {
public:
    Image(int w, int h) : w_(w), h_(h), pixels_(static_cast<std::size_t>(w * h)) {}

    int width() const { return w_; }
    int height() const { return h_; }
    int at(int x, int y) const { return pixels_[index(x, y)]; }
    void set(int x, int y, int v) { pixels_[index(x, y)] = v; }
    const int* data() const { return pixels_.data(); }

private:
    std::size_t index(int x, int y) const { return static_cast<std::size_t>(y * w_ + x); }

    int w_;
    int h_;
    std::vector<int> pixels_;
};

// [task 3] Shape is a base class, so it has a virtual destructor. Because of
//          the destructor, the compiler does not make the move functions.
//          Declare the copy and move functions with "= default" (the rule of five).
class Shape {
public:
    explicit Shape(std::string name) : name_(std::move(name)) {}
    virtual ~Shape() = default;
    Shape(const Shape&) = default;
    Shape& operator=(const Shape&) = default;
    Shape(Shape&&) = default;
    Shape& operator=(Shape&&) = default;

    virtual double area() const = 0;
    const std::string& name() const { return name_; }

    kata::Counted counter{};

private:
    std::string name_;
};

class Circle : public Shape {
public:
    explicit Circle(double r) : Shape("circle"), r_(r) {}
    double area() const override { return std::numbers::pi * r_ * r_; }

private:
    double r_;
};

// [task 4] A Token has an identity: two tokens with the same id must not
//          exist. It cannot be copied and it cannot be moved.
class Token {
public:
    explicit Token(int id) : id_(id) {}
    Token(const Token&) = delete;
    Token& operator=(const Token&) = delete;

    int id() const { return id_; }

private:
    int id_;
};

// [task 5] Socket owns a Conn. Hold it in a std::unique_ptr with a custom
//          deleter that calls conn_close. Then Socket is move-only, and it
//          needs no special member functions (the rule of zero).
struct ConnCloser {
    void operator()(Conn* c) const noexcept { conn_close(c); }
};

class Socket {
public:
    explicit Socket(int port) : c_(conn_open(port)) {}

    int port() const { return c_->port; }
    bool is_open() const { return c_ != nullptr; }

private:
    std::unique_ptr<Conn, ConnCloser> c_;
};
