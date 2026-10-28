# Kata: Bit Operations - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+ (int.bit_count)
# - No external dependencies
#
# IMPORTS:
# - struct: pack/unpack binary data with explicit endianness and sizes
# - sys: sys.byteorder
#
# Python ints have arbitrary precision, so there is no overflow and no
# fixed width - negative numbers behave as if they had infinitely many
# leading 1 bits (two's complement). To emulate a C++ uint32_t, mask with
# & 0xFFFFFFFF. For binary file/network formats, use struct or int.to_bytes.
#
# Key concepts:
# - Operators: & | ^ ~ << >>
# - Binary/hex literals and formatting: 0b1010, 0xff, f"{n:08b}"
# - Bit tricks: test/set/clear/toggle, power-of-two check, lowest set bit
# - bit_length / bit_count (popcount)
# - Fixed-width emulation with masks
# - Byte order: int.to_bytes / from_bytes, struct.pack

import struct
import sys


def show(label: str, n: int, width: int = 8) -> None:
    print(f"  {label:<16} {n:>5}  0b{n & ((1 << width) - 1):0{width}b}")


def main() -> None:
    print("=== Bit Operations Kata ===\n")

    a, b = 0b1100, 0b1010
    print("--- Operators ---")
    show("a", a)
    show("b", b)
    show("a & b (AND)", a & b)
    show("a | b (OR)", a | b)
    show("a ^ b (XOR)", a ^ b)
    show("~a (NOT)", ~a)  # -13: infinite leading ones; masked for display
    show("a << 2", a << 2)
    show("a >> 2", a >> 2)
    print(f"  ~a is {~a} (== -a - 1); mask for unsigned: {~a & 0xFF}\n")

    print("--- Literals & formatting ---")
    print(f"  0b1010={0b1010}, 0o17={0o17}, 0xff={0xff}, 1_000_000={1_000_000}")
    print(f"  bin(42)={bin(42)}, hex(255)={hex(255)}, f'{{42:#010b}}'={42:#010b}")
    print(f"  int('1010', 2)={int('1010', 2)}, int('ff', 16)={int('ff', 16)}\n")

    print("--- Single-bit manipulation ---")
    flags = 0
    flags |= 1 << 3  # Set bit 3
    flags |= 1 << 0  # Set bit 0
    show("set 3 and 0", flags)
    print(f"  bit 3 set? {bool(flags & (1 << 3))}, bit 2 set? {bool(flags & (1 << 2))}")
    flags &= ~(1 << 3)  # Clear bit 3
    show("clear 3", flags)
    flags ^= 1 << 1  # Toggle bit 1
    show("toggle 1", flags)
    print()

    print("--- Tricks ---")
    for n in (16, 18):
        print(f"  {n} is power of two: {n > 0 and n & (n - 1) == 0}")
    n = 0b10110000
    print(f"  lowest set bit of {n:#b}: {n & -n:#b}")
    print(f"  bit_length({n}) = {n.bit_length()}, bit_count (popcount) = {n.bit_count()}")
    x, y = 5, 9
    x ^= y
    y ^= x
    x ^= y  # XOR swap (just use x, y = y, x in real code)
    print(f"  XOR swap: x={x}, y={y}")
    print(f"  is odd via &1: {[k for k in range(8) if k & 1]}\n")

    print("--- Fixed-width emulation ---")
    MASK32 = 0xFFFFFFFF
    print(f"  0xFFFFFFFF + 1 in Python: {0xFFFFFFFF + 1:#x} (no overflow)")
    print(f"  as uint32: {(0xFFFFFFFF + 1) & MASK32:#x}")

    def rotl32(v: int, r: int) -> int:
        return ((v << r) | (v >> (32 - r))) & MASK32

    print(f"  rotl32(0x80000001, 1) = {rotl32(0x80000001, 1):#010x}")

    def to_signed32(v: int) -> int:
        return v - (1 << 32) if v & 0x80000000 else v

    print(f"  0xFFFFFFFE as int32 = {to_signed32(0xFFFFFFFE)}\n")

    print("--- Bytes & endianness ---")
    value = 0x12345678
    print(f"  native byteorder: {sys.byteorder}")
    print(f"  big:    {value.to_bytes(4, 'big').hex(' ')}")
    print(f"  little: {value.to_bytes(4, 'little').hex(' ')}")
    print(f"  from_bytes: {int.from_bytes(b'\x01\x00', 'little')}")
    # struct: '<' little-endian, '>' / '!' big/network. I=uint32, H=uint16, b=int8
    packed = struct.pack("!HIb", 8080, value, -1)
    print(f"  struct.pack('!HIb'): {packed.hex(' ')}  ({struct.calcsize('!HIb')} bytes)")
    print(f"  struct.unpack: {struct.unpack('!HIb', packed)}")
    # byteswap a 32-bit value
    swapped = int.from_bytes(value.to_bytes(4, "big"), "little")
    print(f"  byteswap: {value:#x} -> {swapped:#x}")


if __name__ == "__main__":
    main()
