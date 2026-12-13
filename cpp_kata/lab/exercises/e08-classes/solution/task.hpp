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
    explicit Celsius(double v) : v_(v) {
        if (v < -273.15) throw std::invalid_argument("below absolute zero");
    }
    double value() const { return v_; }

    // [task 2] A static factory: make a Celsius from degrees Fahrenheit.
    static Celsius from_fahrenheit(double f) { return Celsius((f - 32.0) * 5.0 / 9.0); }

private:
    double v_;
};

// [task 3] A closed range [lo, hi]. If lo > hi, throw std::invalid_argument.
//          Range(hi) is the range [0, hi]. It delegates to Range(lo, hi),
//          and it is explicit.
class Range {
public:
    Range(double lo, double hi) : lo_(lo), hi_(hi) {
        if (lo > hi) throw std::invalid_argument("lo > hi");
    }
    explicit Range(double hi) : Range(0.0, hi) {}

    bool contains(double x) const { return lo_ <= x && x <= hi_; }
    double width() const { return hi_ - lo_; }

private:
    double lo_;
    double hi_;
};

// [task 4] A Sensor has a name and a Range. Both members are const: they do
//          not change after the constructor. Add the members.
// [task 5] Each Sensor gets an id: 1, 2, 3, ... in the order of construction.
//          Sensor::live() is the number of Sensor objects that exist now.
class Sensor {
public:
    // [task 4]
    Sensor(std::string name, Range range) : name_(std::move(name)), range_(range) {
        // [task 5]
        ++live_;
    }
    // [task 4]
    const std::string& name() const { return name_; }
    bool accepts(Celsius t) const { return range_.contains(t.value()); }

    // [task 5]
    ~Sensor() { --live_; }
    int id() const { return id_; }
    static int live() { return live_; }

private:
    // [task 4]
    const std::string name_;
    const Range range_;
    // [task 5]
    static inline int next_id_ = 1;
    static inline int live_ = 0;
    const int id_ = next_id_++;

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
    void add(double x) {
        values_.push_back(x);
        valid_ = false;
    }
    double mean() const {
        if (!valid_) {
            double sum = 0.0;
            for (double v : values_) sum += v;
            cache_ = values_.empty() ? 0.0 : sum / static_cast<double>(values_.size());
            valid_ = true;
            ++recomputes_;
        }
        return cache_;
    }
    int recomputes() const { return recomputes_; }

private:
    std::vector<double> values_;
    mutable double cache_ = 0.0;
    mutable bool valid_ = false;
    mutable int recomputes_ = 0;
};

// [task 7] Settings: the defaults are interval 60, unit "C", enabled true.
//          Use default member initializers. The default constructor is
//          "= default". Settings(interval) sets only the interval.
class Settings {
public:
    Settings() = default;
    explicit Settings(int interval) : interval_(interval) {}

    int interval() const { return interval_; }
    const std::string& unit() const { return unit_; }
    bool enabled() const { return enabled_; }

private:
    int interval_ = 60;
    std::string unit_ = "C";
    bool enabled_ = true;
};
