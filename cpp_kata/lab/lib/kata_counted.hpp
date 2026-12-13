// kata_counted.hpp - a type that counts its constructors, copies and moves.
//
// Put a kata::Counted member in a class (or use it directly). The tests call
// kata::Counted::reset(), do an operation, and then compare the counters.
#pragma once

namespace kata {

struct Counted {
    static inline int constructed = 0;   // default and value constructors
    static inline int copies = 0;        // copy constructor + copy assignment
    static inline int moves = 0;         // move constructor + move assignment
    static inline int destroyed = 0;

    static void reset() { constructed = copies = moves = destroyed = 0; }

    Counted() { ++constructed; }
    Counted(const Counted&) { ++copies; }
    Counted(Counted&&) noexcept { ++moves; }
    Counted& operator=(const Counted&) { ++copies; return *this; }
    Counted& operator=(Counted&&) noexcept { ++moves; return *this; }
    ~Counted() { ++destroyed; }

    bool operator==(const Counted&) const { return true; }
};

}  // namespace kata
