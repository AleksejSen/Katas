# Solution: strings

The full files are in `exercises/e02-strings/solution/`.

```cpp
// [task 1]
std::vector<std::string_view> split(std::string_view s, char sep) {
    std::vector<std::string_view> out;
    std::size_t start = 0;
    while (true) {
        auto pos = s.find(sep, start);
        if (pos == std::string_view::npos) {
            out.push_back(s.substr(start));
            return out;
        }
        out.push_back(s.substr(start, pos - start));
        start = pos + 1;
    }
}

// [task 2]
std::string_view trim(std::string_view s) {
    constexpr std::string_view blanks = " \t\r\n";
    auto first = s.find_first_not_of(blanks);
    if (first == std::string_view::npos) return {};
    auto last = s.find_last_not_of(blanks);
    return s.substr(first, last - first + 1);
}

// [task 3]
std::string join(const std::vector<std::string>& parts, std::string_view sep) {
    std::string out;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        if (i > 0) out += sep;
        out += parts[i];
    }
    return out;
}

// [task 4]
std::string to_upper(std::string s) {
    for (char& c : s) c = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
    return s;
}

// [task 5]
bool is_palindrome(std::string_view s) {
    std::string clean;
    for (unsigned char c : s)
        if (std::isalnum(c)) clean += static_cast<char>(std::tolower(c));
    return std::ranges::equal(clean, clean | std::views::reverse);
}

// [task 6]
std::string replace_all(std::string_view s, std::string_view from, std::string_view to) {
    std::string out;
    std::size_t start = 0, pos;
    while ((pos = s.find(from, start)) != std::string_view::npos) {
        out += s.substr(start, pos - start);
        out += to;
        start = pos + from.size();
    }
    out += s.substr(start);
    return out;
}

// [task 7]
std::optional<int> parse_int(std::string_view s) {
    int value = 0;
    auto [ptr, ec] = std::from_chars(s.data(), s.data() + s.size(), value);
    if (ec != std::errc{} || ptr != s.data() + s.size()) return std::nullopt;
    return value;
}

// [task 8]
std::map<std::string, std::string> parse_config(std::string_view text) {
    std::map<std::string, std::string> cfg;
    for (auto line : split(text, '\n')) {
        line = trim(line);
        if (line.empty() || line.starts_with('#')) continue;
        auto eq = line.find('=');
        if (eq == std::string_view::npos) continue;
        cfg[std::string(trim(line.substr(0, eq)))] = std::string(trim(line.substr(eq + 1)));
    }
    return cfg;
}

// [task 9]
std::string format_row(std::string_view name, int qty, double price) {
    return std::format("{:<10}|{:>5}|{:>8.2f}", name, qty, price);
}

// [task 10]
std::vector<std::string> words(std::string_view s) {
    std::istringstream in{std::string(s)};
    std::vector<std::string> out;
    for (std::string w; in >> w;) out.push_back(w);
    return out;
}

// [task 11]
std::string reverse_words(std::string_view s) {
    auto w = words(s);
    std::ranges::reverse(w);
    return join(w, " ");
}

// [task 12]
std::string caesar(std::string_view s, int shift) {
    int k = ((shift % 26) + 26) % 26;
    std::string out(s);
    for (char& c : out) {
        if (c >= 'a' && c <= 'z') c = static_cast<char>('a' + (c - 'a' + k) % 26);
        else if (c >= 'A' && c <= 'Z') c = static_cast<char>('A' + (c - 'A' + k) % 26);
    }
    return out;
}

// [task 13]
std::string_view file_stem(std::string_view path) {
    auto slash = path.rfind('/');
    auto name = slash == std::string_view::npos ? path : path.substr(slash + 1);
    auto dot = name.rfind('.');
    if (dot == std::string_view::npos || dot == 0) return name;
    return name.substr(0, dot);
}

// [task 14]
std::string to_hex(std::string_view bytes) {
    std::string out;
    for (unsigned char b : bytes) out += std::format("{:02x}", b);
    return out;
}
```

Includes: `<algorithm>`, `<cctype>`, `<charconv>`, `<format>`, `<ranges>`, `<sstream>`.
