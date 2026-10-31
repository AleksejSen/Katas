# Kata: Strings - Brief code, verbose comments
#
# str is immutable text: every "changing" method returns a NEW string.
# bytes is raw binary data; convert with encode() / decode().
#
# Key concepts:
# - Slicing: s[start:stop:step], negative indices count from the end
# - split / join / strip / replace / find / startswith
# - f-string format spec: {value:<10}, {price:.2f}, {n:,}
# - Build big strings with "".join(parts), not += in a loop
# - Raw strings r"..." keep backslashes (use them for regex)
# - re: search, findall, sub with regular expressions
#
# THEORY
#
# str is Unicode text
#   A str is a sequence of Unicode code points, not bytes. len() counts code
#   points. CPython stores each string with 1, 2 or 4 bytes per character,
#   depending on its widest character (PEP 393), so s[i] is O(1).
#
# Immutability
#   Strings never change. That makes them hashable (usable as dict keys) and
#   safe to share, and it is why every method returns a new string. `s +=
#   piece` in a loop may copy the whole string each time: O(n^2).
#   "".join(parts) measures the total once and copies once: O(n).
#
# Slicing is half-open
#   s[start:stop] includes start, excludes stop. So s[:i] + s[i:] == s and
#   len(s[a:b]) == b - a. An index out of range raises IndexError; a slice out
#   of range just gets shorter. A slice is a new copy.
#
# Text vs bytes: the "Unicode sandwich"
#   Files, sockets and pipes carry bytes. Decode once when data comes in, work
#   with str inside the program, encode once on the way out. UTF-8 uses 1 byte
#   for ASCII, 2 for "ï", 3 for "☕". decode(errors="replace") survives broken
#   input instead of raising UnicodeDecodeError.
#
# Literals and escapes
#   '...' and "..." are the same; triple quotes span lines. Backslash starts an
#   escape: \n newline, \t tab, \\ a real backslash. r"..." turns escapes off,
#   which is why regex patterns are raw: "\d" is not a valid str escape
#   (SyntaxWarning since 3.12) but r"\d" passes the backslash to re.
#
# How f-strings format
#   f"{value:spec}" calls format(value, spec), which calls the type's
#   __format__. !r uses repr() instead of str(). The spec mini-language is
#   [[fill]align][sign][width][,][.precision][type], e.g. {x:*>10,.2f}.
#
# Regular expressions
#   re compiles the pattern into a matcher (and caches it). search() finds the
#   first match anywhere, match() only at the start, fullmatch() the whole
#   string. ( ) captures a group, (?:...) groups without capturing,
#   (?P<name>...) names it. * and + are greedy; *? and +? take as little as
#   possible. Prefer plain str methods when they are enough.

import re

print("=== Strings Kata ===\n")

s = "Hello, World"
print(f"s[0]={s[0]!r} s[-1]={s[-1]!r} s[0:5]={s[0:5]!r} s[7:]={s[7:]!r} reversed={s[::-1]!r}")
print(f"len={len(s)}, 'World' in s: {'World' in s}")

messy = "   Python  is   fun   "
print(f"\nstrip:   {messy.strip()!r}")
print(f"split(): {messy.split()}")
print(f"join:    {' '.join(messy.split())!r}")
print(f"split(','): {'a,b,,c'.split(',')}")
print(f"upper/lower/title: {s.upper()} {s.lower()} {'hello world'.title()}")
print(f"replace: {s.replace('World', 'Python')}")
print(f"find('o'): {s.find('o')}, missing: {s.find('z')}, count('l'): {s.count('l')}")
print(f"startswith: {s.startswith('Hell')}, removeprefix: {'test_add'.removeprefix('test_')}")
print(f"isdigit: {'123'.isdigit()}, zfill: {'7'.zfill(3)}")

# === Formatting ===
item, qty, price = "Widget", 3, 4.5
print(f"\n|{item:<10}|{qty:>4}|{price:>8.2f}|")   # < left, > right, .2f two decimals
print(f"|{'center':^10}| {1234567:,} | {0.075:.1%} | {255:#x} | {5:08b}")

# === Building ===
print(f"\njoined: {'-'.join(str(n) for n in range(5))}")
print(f"raw string: {r'C:\new\table'}")

# === Unicode and bytes ===
word = "naïve ☕"
data = word.encode("utf-8")
print(f"\nchars={len(word)}, bytes={len(data)}: {data}")
print(f"decoded: {data.decode('utf-8')}, ord('A')={ord('A')}, chr(9749)={chr(9749)}")

# === Regular expressions ===
log = "2026-10-28 ERROR timeout after 30s; 2026-10-29 WARN slow 12s"
m = re.search(r"(\d{4})-(\d{2})-(\d{2}) (\w+)", log)  # First match
print(f"\nsearch: year={m.group(1)}, level={m.group(4)}")
print(f"findall: {re.findall(r'(\d+)s\b', log)}")    # Every match, groups only
print(f"sub: {re.sub(r'\d+s', '<time>', log)}")
