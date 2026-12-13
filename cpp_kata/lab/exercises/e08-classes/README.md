# Classes: constructors, explicit, const and static members

**Scenario:** A weather station reads temperature sensors. The old code uses
plain `double` values for each temperature and range. Thus a caller can
easily give a Fahrenheit value where the code expects Celsius. Make small
classes that keep their values correct.

Work directory: `kata path e8` · File: `task.hpp`

All tasks are in `task.hpp`. Do not change the public interface. You can
add private members.

---

## Tasks

### Celsius

1. The constructor stores the value. It is `explicit`. A value below
   `-273.15` throws `std::invalid_argument`. `value()` returns the value.
2. Write the static member function `Celsius::from_fahrenheit(f)`. The
   formula is `(f - 32) * 5 / 9`.

### Range

3. `Range(lo, hi)` sets the members in the member initializer list. If
   `lo > hi`, it throws `std::invalid_argument`. `Range(hi)` is the range
   `[0, hi]`. It is `explicit`, and it delegates to `Range(lo, hi)`. Write
   `contains(x)` (both ends are in the range) and `width()`.

### Sensor

4. Add two `const` members: the name and the `Range`. Set them in the
   member initializer list. `name()` returns a `const` reference.
   `accepts(t)` is true if the range contains `t`.
5. Each `Sensor` gets an id: 1, 2, 3, and so on. `Sensor::live()` returns
   the number of `Sensor` objects that exist now. Use `static` members.

### Stats and Settings

6. `Stats::mean()` is a `const` function, but it keeps the result in a
   cache. It computes the mean again only after `add()`. `recomputes()`
   tells how many times `mean()` computed the mean.
7. `Settings` has default values: interval 60, unit `"C"`, enabled `true`.
   Use default member initializers. The default constructor is
   `= default`. `Settings(interval)` sets only the interval.

The check also has **compile-fail tests**: `Celsius c = 20.0;` must not
compile, and a `double` must not convert to a `Range`.

---

Check your work: `kata check e8`
