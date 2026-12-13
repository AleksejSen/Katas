// Task 5: this header causes compile errors and link errors.

struct Rect {
    double w;
    double h;
};

int area_calls = 0;

double area(const Rect& r) {
    ++area_calls;
    return r.w * r.h;
}
