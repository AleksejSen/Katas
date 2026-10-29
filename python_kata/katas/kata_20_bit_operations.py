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
