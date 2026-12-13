# Solution: classes

The full file is in `exercises/e08-classes/solution/task.hpp`.

## Tasks 1 and 2: Celsius

```cpp
class Celsius {
public:
    explicit Celsius(double v) : v_(v) {
        if (v < -273.15) throw std::invalid_argument("below absolute zero");
    }
    double value() const { return v_; }

    static Celsius from_fahrenheit(double f) { return Celsius((f - 32.0) * 5.0 / 9.0); }

private:
    double v_;
};
```

The factory uses the constructor. Thus the range test is in one place.

## Task 3: Range

```cpp
Range(double lo, double hi) : lo_(lo), hi_(hi) {
    if (lo > hi) throw std::invalid_argument("lo > hi");
}
explicit Range(double hi) : Range(0.0, hi) {}

bool contains(double x) const { return lo_ <= x && x <= hi_; }
double width() const { return hi_ - lo_; }
```

`Range(-1.0)` throws, because the delegating constructor runs the test.

## Tasks 4 and 5: Sensor

```cpp
Sensor(std::string name, Range range) : name_(std::move(name)), range_(range) {
    ++live_;
}
~Sensor() { --live_; }

const std::string& name() const { return name_; }
bool accepts(Celsius t) const { return range_.contains(t.value()); }
int id() const { return id_; }
static int live() { return live_; }

private:
const std::string name_;
const Range range_;
static inline int next_id_ = 1;
static inline int live_ = 0;
const int id_ = next_id_++;
```

- `name` is a parameter by value. The constructor moves it into the member.
- `Range` has no default constructor. Thus `range_` must be in the list.
- `id_` has a default member initializer. It runs in each constructor.
- The destructor decreases `live_`. Without it, `live()` only increases.

## Task 6: Stats

```cpp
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

private:
std::vector<double> values_;
mutable double cache_ = 0.0;
mutable bool valid_ = false;
mutable int recomputes_ = 0;
```

`values_` is not `mutable`: only `add()` changes it.

## Task 7: Settings

```cpp
Settings() = default;
explicit Settings(int interval) : interval_(interval) {}

private:
int interval_ = 60;
std::string unit_ = "C";
bool enabled_ = true;
```

The second constructor does not repeat the defaults of `unit_` and
`enabled_`. If a default changes, you change one line only.
