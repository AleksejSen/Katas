# Kata: Argument Parsing - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.9+ (BooleanOptionalAction)
# - No external dependencies (argparse is in the standard library;
#   the C++ kata needed CLI11 for the same job)
#
# IMPORTS:
# - argparse: declarative command-line parsing with auto-generated --help
# - pathlib: Path as an argument type
# - sys: sys.argv
#
# Try it:
#   python3 kata_arg_parsing.py --help
#   python3 kata_arg_parsing.py greet Alice -n 2 --shout
#   python3 kata_arg_parsing.py sum 1 2 3.5
#   python3 kata_arg_parsing.py -v copy src.txt dst.txt --no-overwrite
# With no arguments it runs a few demo command lines.
#
# Key concepts:
# - Positional vs optional arguments (--flag / -f)
# - type= conversion and validation, choices=, default=
# - nargs: '?', '*', '+', N
# - action: store_true, count, append, BooleanOptionalAction (--x / --no-x)
# - Mutually exclusive groups
# - Subcommands (git-style) with set_defaults(func=...)
# - Custom type functions raising ArgumentTypeError
# - parse_args(list) for testing without a real command line

import argparse
import sys
from pathlib import Path


def positive_int(text: str) -> int:
    value = int(text)
    if value <= 0:
        raise argparse.ArgumentTypeError(f"{value} is not a positive integer")
    return value


def cmd_greet(args: argparse.Namespace) -> None:
    msg = f"Hello, {args.name}!"
    for _ in range(args.times):
        print(f"  {msg.upper() if args.shout else msg}")


def cmd_sum(args: argparse.Namespace) -> None:
    print(f"  sum of {args.numbers} = {sum(args.numbers)}")


def cmd_copy(args: argparse.Namespace) -> None:
    print(f"  would copy {args.src} -> {args.dst} (overwrite={args.overwrite}, verbosity={args.verbose})")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="kata",
        description="Demonstrates argparse features.",
        epilog="Example: kata greet Alice -n 3",
    )
    # === Global options ===
    # action="count": -v -> 1, -vvv -> 3
    parser.add_argument("-v", "--verbose", action="count", default=0, help="increase verbosity")
    parser.add_argument("--version", action="version", version="%(prog)s 1.0")

    # Mutually exclusive: at most one of these may be given
    fmt = parser.add_mutually_exclusive_group()
    fmt.add_argument("--json", action="store_true", help="JSON output")
    fmt.add_argument("--yaml", action="store_true", help="YAML output")

    # === Subcommands ===
    sub = parser.add_subparsers(dest="command", required=True, metavar="COMMAND")

    greet = sub.add_parser("greet", help="greet someone")
    greet.add_argument("name", help="who to greet")  # Positional: required
    greet.add_argument("-n", "--times", type=positive_int, default=1, help="repeat count (default: %(default)s)")
    greet.add_argument("--shout", action="store_true", help="uppercase output")
    greet.set_defaults(func=cmd_greet)  # Dispatch target

    total = sub.add_parser("sum", help="add numbers")
    total.add_argument("numbers", type=float, nargs="+", help="one or more numbers")
    total.set_defaults(func=cmd_sum)

    copy = sub.add_parser("copy", help="copy a file")
    copy.add_argument("src", type=Path)
    copy.add_argument("dst", type=Path)
    copy.add_argument("--overwrite", action=argparse.BooleanOptionalAction, default=True)
    copy.add_argument("--exclude", action="append", default=[], help="repeatable")
    copy.add_argument("--mode", choices=["fast", "safe"], default="safe")
    copy.set_defaults(func=cmd_copy)

    return parser


def main() -> None:
    parser = build_parser()

    if len(sys.argv) > 1:  # Real command line
        args = parser.parse_args()
        args.func(args)
        return

    print("=== Argument Parsing Kata ===\n")
    demos = [
        ["greet", "Alice", "-n", "2", "--shout"],
        ["sum", "1", "2", "3.5"],
        ["-vv", "copy", "a.txt", "b.txt", "--no-overwrite", "--exclude", "*.tmp", "--exclude", "*.bak"],
    ]
    for argv in demos:
        args = parser.parse_args(argv)  # Parse an explicit list (great for tests)
        print(f"$ kata {' '.join(argv)}")
        print(f"  Namespace: {vars(args) | {'func': args.func.__name__}}")
        args.func(args)
        print()

    # === Errors ===
    # argparse prints usage + error to stderr and calls sys.exit(2).
    for bad in (["greet", "Bob", "-n", "0"], ["--json", "--yaml", "sum", "1"], ["sum"]):
        print(f"$ kata {' '.join(bad)}")
        try:
            parser.parse_args(bad)
        except SystemExit as e:
            print(f"  -> exit code {e.code} (error printed to stderr)\n")

    # parse_known_args leaves unknown options for someone else (e.g. passthrough)
    known, rest = parser.parse_known_args(["sum", "1", "--unknown", "x"])
    print(f"parse_known_args: numbers={known.numbers}, leftover={rest}\n")

    print("Help text:")
    print(parser.format_help())


if __name__ == "__main__":
    main()
