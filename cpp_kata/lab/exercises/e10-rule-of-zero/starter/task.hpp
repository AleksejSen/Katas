// e10: the rule of zero, three and five. All tasks are in this file.
// Do not change the public interface.
#pragma once

#include <algorithm>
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

    // TODO: task 1. Are these functions necessary?
    Person(const Person& other) : counter(other.counter), name_(other.name_), email_(other.email_) {}
    Person& operator=(const Person& other) {
        name_ = other.name_;
        counter = other.counter;
        return *this;
    }
    ~Person() {}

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
    // TODO: task 2. Use a std::vector<int> and the rule of zero.
    Image(int w, int h) : w_(w), h_(h), pixels_(new int[static_cast<std::size_t>(w * h)]{}) {}
    Image(const Image& o) : w_(o.w_), h_(o.h_), pixels_(new int[static_cast<std::size_t>(o.w_ * o.h_)]) {
        std::copy_n(o.pixels_, w_ * h_, pixels_);
    }
    Image& operator=(const Image& o) {
        Image tmp(o);
        std::swap(w_, tmp.w_);
        std::swap(h_, tmp.h_);
        std::swap(pixels_, tmp.pixels_);
        return *this;
    }
    ~Image() { delete[] pixels_; }

    int width() const { return w_; }
    int height() const { return h_; }
    int at(int x, int y) const { return pixels_[index(x, y)]; }
    void set(int x, int y, int v) { pixels_[index(x, y)] = v; }
    const int* data() const { return pixels_; }

private:
    std::size_t index(int x, int y) const { return static_cast<std::size_t>(y * w_ + x); }

    int w_;
    int h_;
    int* pixels_;
};

// [task 3] Shape is a base class, so it has a virtual destructor. Because of
//          the destructor, the compiler does not make the move functions.
//          Declare the copy and move functions with "= default" (the rule of five).
class Shape {
public:
    explicit Shape(std::string name) : name_(std::move(name)) {}
    virtual ~Shape() {}
    // TODO: task 3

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
    // TODO: task 4

    int id() const { return id_; }

private:
    int id_;
};

// [task 5] Socket owns a Conn. Hold it in a std::unique_ptr with a custom
//          deleter that calls conn_close. Then Socket is move-only, and it
//          needs no special member functions (the rule of zero).
class Socket {
public:
    // TODO: task 5. Use a std::unique_ptr with a custom deleter.
    explicit Socket(int port) : c_(conn_open(port)) {}
    ~Socket() { conn_close(c_); }

    int port() const { return c_->port; }
    bool is_open() const { return c_ != nullptr; }

private:
    Conn* c_;
};
