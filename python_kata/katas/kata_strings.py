# Kata: Strings - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.9+ (removeprefix/removesuffix)
# - No external dependencies
#
# IMPORTS:
# - re: regular expressions
# - textwrap: dedent / wrap / shorten
# - string: Template for safe substitution
#
# str is an immutable sequence of Unicode code points. Every "modifying"
# method returns a NEW string. bytes is the separate type for raw binary
# data - convert with encode()/decode().
#
# Key concepts:
# - Literals: '', "", triple quotes, raw strings r'', f-strings
# - Indexing and slicing: s[i], s[start:stop:step], negative indices
# - Common methods: split, join, strip, replace, find, startswith, case methods
# - Formatting: f-strings and format spec mini-language
# - Building strings efficiently: ''.join(parts), not += in a loop
# - str vs bytes, encode/decode
# - Regular expressions with re

import re
import textwrap
from string import Template


def main() -> None:
    print("=== Strings Kata ===\n")

    # === Literals ===
    single = 'It\'s'  # Escape with backslash
    double = "It's"  # Or use the other quote type
    multi = """Line 1
Line 2"""
    raw = r"C:\new\table"  # Raw: backslashes are literal (great for regex)
    print(single, double, repr(multi), raw, sep=" | ")
    # Adjacent literals are concatenated at compile time
    long_text = "part one, " "part two"
    print(long_text, "\n")

    # === Indexing and Slicing ===
    s = "Hello, World"
    print(f"s[0]={s[0]!r} s[-1]={s[-1]!r}")
    print(f"s[0:5]={s[0:5]!r} s[7:]={s[7:]!r} s[:-7]={s[:-7]!r}")
    print(f"s[::2]={s[::2]!r} reversed={s[::-1]!r}")
    print(f"len={len(s)}, 'World' in s: {'World' in s}")
    # s[0] = 'h'  -> TypeError: strings are immutable
    print()

    # === Common Methods ===
    messy = "   Python  is   fun   "
    print(f"strip:   {messy.strip()!r}")
    print(f"split(): {messy.split()}  (splits on any whitespace run)")
    print(f"join:    {' '.join(messy.split())!r}  (normalize whitespace)")
    csv_line = "a,b,,c"
    print(f"split(','): {csv_line.split(',')}")
    print(f"partition: {'key=value=x'.partition('=')}")
    print(f"upper/lower/title: {s.upper()} {s.lower()} {'hello world'.title()}")
    print(f"replace: {s.replace('World', 'Python')}")
    print(f"find: {s.find('o')}, rfind: {s.rfind('o')}, missing: {s.find('z')}")
    print(f"count('l'): {s.count('l')}")
    print(f"startswith: {s.startswith('Hell')}, endswith tuple: {'a.py'.endswith(('.py', '.pyi'))}")
    print(f"removeprefix: {'test_add'.removeprefix('test_')}")
    print(f"isdigit: {'123'.isdigit()}, isalpha: {'abc'.isalpha()}, isspace: {'  '.isspace()}")
    print(f"zfill / center / ljust: {'7'.zfill(3)} [{'hi'.center(6, '*')}] [{'hi'.ljust(5)}]\n")

    # === Formatting ===
    # f-string format spec: {value:[fill][align][width][,][.precision][type]}
    item, qty, price = "Widget", 3, 4.5
    print(f"{item:<10}|{qty:>4}|{price:>8.2f}|")
    print(f"{'left':<8}|{'center':^8}|{'right':>8}|")
    print(f"hex {255:#x}, bin {5:08b}, sci {12345.678:.2e}, pct {0.075:.1%}")
    width = 12
    print(f"Nested spec: [{item:>{width}}]")
    # Older styles you'll see in existing code:
    print("%s costs %.2f" % (item, price))
    print("{} costs {:.2f}".format(item, price))
    # Template: safe substitution for user-provided templates
    print(Template("Hello $who").substitute(who="Template"), "\n")

    # === Building strings efficiently ===
    # Strings are immutable, so += in a loop may copy repeatedly.
    # Collect pieces in a list and join once.
    parts = [str(n) for n in range(5)]
    print(f"joined: {'-'.join(parts)}\n")

    # === Unicode, bytes, encoding ===
    word = "naïve ☕"
    data = word.encode("utf-8")  # str -> bytes
    print(f"chars={len(word)}, bytes={len(data)}, data={data}")
    print(f"decoded back: {data.decode('utf-8')}")
    print(f"ord('A')={ord('A')}, chr(9749)={chr(9749)}")
    print(f"casefold for comparisons: {'Straße'.casefold() == 'STRASSE'.casefold()}\n")

    # === textwrap ===
    doc = """\
        Indented text from
        a triple-quoted string."""
    print(textwrap.dedent(doc))
    print(textwrap.shorten("The quick brown fox jumps over the lazy dog", width=25), "\n")

    # === Regular Expressions ===
    # Use raw strings for patterns. re.compile once if you reuse it.
    log = "2026-10-28 ERROR [db] timeout after 30s; 2026-10-29 WARN [api] slow 12s"
    pattern = re.compile(r"(?P<date>\d{4}-\d{2}-\d{2}) (?P<level>\w+) \[(?P<mod>\w+)\]")
    for m in pattern.finditer(log):
        print(f"  {m['date']} {m['level']:<5} module={m['mod']}")
    print(f"findall numbers+s: {re.findall(r'(\d+)s\b', log)}")
    print(f"sub: {re.sub(r'\d+s', '<dur>', log)[:45]}...")
    print(f"split on ; or ,: {re.split(r'[;,]\s*', 'a, b;c')}")
    if (m := re.fullmatch(r"[\w.]+@\w+\.\w+", "me@example.com")) is not None:
        print(f"fullmatch email: {m.group()}")


if __name__ == "__main__":
    main()
