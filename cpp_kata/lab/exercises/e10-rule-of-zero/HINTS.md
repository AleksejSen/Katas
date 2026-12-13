# Hints: the rule of zero, three and five

1. `std::string` and `kata::Counted` copy and move correctly. Remove the
   three functions. The compiler makes all six, and they are correct.
2. Make the member `std::vector<int> pixels_;`. Construct it with the size:
   `pixels_(static_cast<std::size_t>(w * h))`. `data()` returns
   `pixels_.data()`. Then remove the copy functions and the destructor.
3. Write `virtual ~Shape() = default;`. Then add the four lines
   `Shape(const Shape&) = default;`, `Shape(Shape&&) = default;` and the two
   assignments. `Circle` does not need any of them.
4. `Token(const Token&) = delete;` and `Token& operator=(const Token&) = delete;`.
   A deleted copy constructor is "declared". Thus the compiler does not make
   the move functions either.
5. Write a deleter: `struct ConnCloser { void operator()(Conn* c) const noexcept { conn_close(c); } };`.
   The member is `std::unique_ptr<Conn, ConnCloser> c_;`. `port()` uses
   `c_->port`.
6. Read section 3 of `kata learn e10`: the table tells which functions the
   compiler makes. A move falls back to the copy constructor if there is no
   move constructor.
