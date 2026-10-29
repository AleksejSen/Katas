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
