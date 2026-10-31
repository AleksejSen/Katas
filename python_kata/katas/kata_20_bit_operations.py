# Kata: Bit Operations - Brief code, verbose comments
#
# Python ints never overflow and have no fixed width. To act like a C uint32_t,
# mask with & 0xFFFFFFFF. For binary formats use int.to_bytes or struct.
#
# Key concepts:
# - Operators: & | ^ ~ << >>
# - Literals and formatting: 0b1010, 0xff, f"{n:08b}"
# - Set / clear / toggle / test a single bit
# - bit_count (number of 1 bits), bit_length
# - Byte order: to_bytes / from_bytes, struct.pack / unpack
#
# THEORY
#
# Infinite two's complement
#   Python ints act like two's complement numbers with an endless row of sign
#   bits: -1 is ...11111111. That's why ~x == -x - 1, and why x & 0xFF gives
#   the low byte even for negative x. bin(-5) prints '-0b101' (sign and
#   magnitude), not the bits: mask first to see them, bin(-5 & 0xFF).
#
# Simulating fixed-width integers
#   Mask after every operation: (a + b) & 0xFFFFFFFF behaves like uint32_t.
#   Turn an unsigned 32-bit value into a signed one with
#       (x ^ 0x80000000) - 0x80000000
#   or int.from_bytes(data, "little", signed=True).
#
# Shifts
#   x << n is x * 2**n and never overflows. x >> n is floor division by 2**n
#   and keeps the sign: -8 >> 1 == -4 (an arithmetic shift).
#
# Handy identities
#   x & (x - 1)   clears the lowest set bit (0 means x > 0 is a power of two) x
#   & -x        keeps only the lowest set bit x ^ x == 0    so XOR of a list
#   cancels pairs and leaves the odd one out
#
# Operator precedence differs from C
#   In Python & ^ | bind TIGHTER than comparisons, so x & 1 == 0 means (x & 1)
#   == 0 as you'd hope (C does it the other way). But + and - bind tighter than
#   shifts: 1 << n - 1 is 1 << (n - 1).
#
# Endianness
#   The order of bytes in memory or on the wire. Network protocols use
#   big-endian ("network order"); x86 and most ARM CPUs are little-endian
#   (sys.byteorder tells you).
#
# struct and padding
#   The first character of a struct format sets order and layout: "@" (the
#   default) uses native order AND native C alignment, inserting padding bytes;
#   "<", ">" and "!" use standard sizes with no padding. For file formats and
#   protocols always state one of those.
#
# Related types
#   bytes (immutable) and bytearray (mutable) hold raw bytes; memoryview slices
#   them without copying; IntFlag (kata 11) gives bits readable names.

import struct


def show(label: str, n: int) -> None:
    print(f"  {label:<12} {n:>4}  {n & 0xFF:08b}")  # & 0xFF: show the low 8 bits


print("=== Bit Operations Kata ===\n")

a, b = 0b1100, 0b1010
show("a", a)
show("b", b)
show("a & b", a & b)  # AND: 1 where both are 1
show("a | b", a | b)  # OR: 1 where either is 1
show("a ^ b", a ^ b)  # XOR: 1 where they differ
show("~a", ~a)        # NOT: -13, i.e. -a - 1
show("a << 2", a << 2)
show("a >> 2", a >> 2)

print(f"\n0b1010={0b1010}, 0xff={0xff}, bin(42)={bin(42)}, int('ff', 16)={int('ff', 16)}")

# === One bit at a time ===
flags = 0
flags |= 1 << 3   # Set bit 3
flags |= 1 << 0   # Set bit 0
print()
show("set 3, 0", flags)
flags &= ~(1 << 3)  # Clear bit 3
show("clear 3", flags)
flags ^= 1 << 1   # Toggle bit 1
show("toggle 1", flags)
print(f"  bit 1 set? {bool(flags & (1 << 1))}")

n = 0b10110000
print(f"\nbit_count({n:#b}) = {n.bit_count()}, bit_length = {n.bit_length()}")
print(f"16 is a power of two: {16 & (16 - 1) == 0}")
print(f"0xFFFFFFFF + 1 as uint32 = {(0xFFFFFFFF + 1) & 0xFFFFFFFF}")

# === Bytes and endianness ===
value = 0x12345678
print(f"\nbig endian:    {value.to_bytes(4, 'big').hex(' ')}")
print(f"little endian: {value.to_bytes(4, 'little').hex(' ')}")
# struct format: ! = network (big) order, H = uint16, I = uint32
packed = struct.pack("!HI", 8080, value)
print(f"struct.pack:   {packed.hex(' ')} -> unpack {struct.unpack('!HI', packed)}")
