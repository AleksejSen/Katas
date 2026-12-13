#pragma once

struct Rect {
    double w;
    double h;
};

inline int area_calls = 0;

inline double area(const Rect& r) {
    ++area_calls;
    return r.w * r.h;
}
