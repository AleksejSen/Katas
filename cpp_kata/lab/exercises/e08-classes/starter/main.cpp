// main.cpp: your own program for e08. The check does not use this file.
// Change it as you like: add prints, try your functions, look at the output.
//   make build 8   compile only: you see all compiler errors and warnings
//   make run 8     compile, then run
// The flags are the same as in the check (-Werror and the sanitizers).
// A task that is not done yet throws "TODO". kata::step prints it and continues.
#include <print>
#include <string>
#include <vector>

#include "kata_run.hpp"
#include "task.hpp"

int main() {
    kata::step("Celsius", [] {
        const Celsius c(21.5);
        std::println("c = {}", c.value());
        std::println("212 F = {} C", Celsius::from_fahrenheit(212.0).value());
        Celsius too_cold(-300.0);   // throws
    });
    kata::step("Range and Sensor", [] {
        const Sensor s("roof", Range(-30.0, 50.0));
        std::println("{} id={} accepts 20 C: {}", s.name(), s.id(), s.accepts(Celsius(20.0)));
        std::println("live sensors: {}", Sensor::live());
    });
    kata::step("Stats", [] {
        Stats st;
        st.add(2.0);
        st.add(4.0);
        std::println("mean = {}", st.mean());
        std::println("mean = {}", st.mean());
        std::println("recomputes = {}", st.recomputes());   // 1: the second mean() uses the cache
    });
}
