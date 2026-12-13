// e08: classes. All tasks are in this file. Do not change the public interface.
#pragma once

#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

// [task 1] A temperature in degrees Celsius. The constructor is explicit.
//          A value below -273.15 throws std::invalid_argument.
class Celsius {
public:
    Celsius(double /*v*/) { throw std::logic_error("TODO: task 1"); }
    double value() const { throw std::logic_error("TODO: task 1"); }

    // [task 2] A static factory: make a Celsius from degrees Fahrenheit.
    static Celsius from_fahrenheit(double /*f*/) { throw std::logic_error("TODO: task 2"); }
};

// [task 3] A closed range [lo, hi]. If lo > hi, throw std::invalid_argument.
//          Range(hi) is the range [0, hi]. It delegates to Range(lo, hi),
//          and it is explicit.
class Range {
public:
    Range(double /*lo*/, double /*hi*/) { throw std::logic_error("TODO: task 3"); }
    Range(double /*hi*/) { throw std::logic_error("TODO: task 3"); }

    bool contains(double /*x*/) const { throw std::logic_error("TODO: task 3"); }
    double width() const { throw std::logic_error("TODO: task 3"); }
};

// [task 4] A Sensor has a name and a Range. Both members are const: they do
//          not change after the constructor. Add the members.
// [task 5] Each Sensor gets an id: 1, 2, 3, ... in the order of construction.
//          Sensor::live() is the number of Sensor objects that exist now.
class Sensor {
public:
    // [task 4]
    Sensor(std::string /*name*/, Range /*range*/) { throw std::logic_error("TODO: task 4"); }
    const std::string& name() const { throw std::logic_error("TODO: task 4"); }
    bool accepts(Celsius /*t*/) const { throw std::logic_error("TODO: task 4"); }

    // [task 5]
    int id() const { throw std::logic_error("TODO: task 5"); }
    static int live() { throw std::logic_error("TODO: task 5"); }

    // [end]
public:
    Sensor(const Sensor&) = delete;
    Sensor& operator=(const Sensor&) = delete;
};

// [task 6] Stats collects values. mean() is const, but it keeps the result
//          in a cache. It computes the mean again only after add().
//          recomputes() tells how many times mean() computed the mean.
//          The mean of no values is 0.0.
class Stats {
public:
    void add(double /*x*/) {}
    double mean() const { throw std::logic_error("TODO: task 6"); }
    int recomputes() const { throw std::logic_error("TODO: task 6"); }
};

// [task 7] Settings: the defaults are interval 60, unit "C", enabled true.
//          Use default member initializers. The default constructor is
//          "= default". Settings(interval) sets only the interval.
class Settings {
public:
    Settings() { throw std::logic_error("TODO: task 7"); }
    explicit Settings(int /*interval*/) { throw std::logic_error("TODO: task 7"); }

    int interval() const { throw std::logic_error("TODO: task 7"); }
    const std::string& unit() const { throw std::logic_error("TODO: task 7"); }
    bool enabled() const { throw std::logic_error("TODO: task 7"); }
};
