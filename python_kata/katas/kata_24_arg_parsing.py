# Kata: Argument Parsing - Brief code, verbose comments
#
# Try it:
#   python3 kata_24_arg_parsing.py --help
#   python3 kata_24_arg_parsing.py greet Alice -n 2 --shout
#   python3 kata_24_arg_parsing.py sum 1 2 3.5
# With no arguments it runs a few demo command lines.
#
# Key concepts:
# - Positional arguments are required, --options are optional
# - type= converts the text (and rejects bad input), default= fills gaps
# - action="store_true" for flags, action="count" for -vvv
# - nargs="+" collects one or more values into a list
# - Subcommands (git-style) dispatch with set_defaults(func=...)
# - parse_args(list) parses a given list instead of sys.argv (handy in tests)
#
# THEORY
#
# What a program receives
#   The OS hands a program a list of strings. The shell has already split the
#   words, removed the quotes and expanded *.txt, so Python never sees them.
#   sys.argv[0] is the script name and the rest are arguments. Everything is
#   text: converting to numbers is your job (or argparse's type=).
#
# Command-line conventions (POSIX / GNU)
#       -n 2  or  -n2          short option with a value
#       -vv                    short flags combined
#       --times 2  or  --times=2
#       --                     end of options: a later "-x" is a positional
#   Options may come before or after positionals.
#
# Exit codes and streams
#   0 means success, anything else failure; argparse uses 2 for usage errors.
#   sys.exit("message") prints to stderr and exits with 1. Write results to
#   stdout and messages/errors to stderr, so `prog | other` passes only data.
#
# How argparse works
#   You DESCRIBE the arguments and it does the rest: parses, converts,
#   validates, generates --help and usage, and returns a Namespace. type= can
#   be any callable taking one string: int, float, pathlib.Path, or your own
#   function that raises argparse.ArgumentTypeError. The attribute name comes
#   from the long option: --dry-run becomes args.dry_run.
#
# Subcommands
#   Each subparser is a complete parser of its own. set_defaults(func=...) is
#   the usual dispatch idiom: after parsing, args.func(args) calls the right
#   handler.
#
# Testable design
#   Write main(argv=None) and call parser.parse_args(argv): None means
#   sys.argv[1:], and tests pass a list.
#
# Configuration layers
#   Common precedence: command line > environment variables > config file >
#   defaults. Third-party alternatives: click and typer (typer builds the
#   parser from type hints).

import argparse
import sys


def cmd_greet(args: argparse.Namespace) -> None:
    msg = f"Hello, {args.name}!"
    for _ in range(args.times):
        print(f"  {msg.upper() if args.shout else msg}")


def cmd_sum(args: argparse.Namespace) -> None:
    print(f"  sum = {sum(args.numbers)}")


parser = argparse.ArgumentParser(prog="kata", description="argparse demo")
parser.add_argument("-v", "--verbose", action="count", default=0)  # -vv -> 2
sub = parser.add_subparsers(dest="command", required=True)

greet = sub.add_parser("greet", help="greet someone")
greet.add_argument("name")                                 # Positional
greet.add_argument("-n", "--times", type=int, default=1)   # "-n 2" -> int 2
greet.add_argument("--shout", action="store_true")         # Present -> True
greet.set_defaults(func=cmd_greet)

total = sub.add_parser("sum", help="add numbers")
total.add_argument("numbers", type=float, nargs="+")
total.add_argument("--mode", choices=["fast", "safe"], default="safe")  # Only these
total.set_defaults(func=cmd_sum)


if __name__ == "__main__":
    if len(sys.argv) > 1:  # Real command line
        args = parser.parse_args()
        args.func(args)
        sys.exit()

    print("=== Argument Parsing Kata ===\n")
    for argv in (["greet", "Alice", "-n", "2", "--shout"], ["-vv", "sum", "1", "2", "3.5"]):
        args = parser.parse_args(argv)
        print(f"$ kata {' '.join(argv)}")
        print(f"  {vars(args) | {'func': args.func.__name__}}")  # Namespace -> dict
        args.func(args)

    # Bad input: argparse prints the error to stderr and exits with code 2
    print("\n$ kata sum abc")
    try:
        parser.parse_args(["sum", "abc"])
    except SystemExit as e:
        print(f"  exit code {e.code}")

    print("\n" + greet.format_help())  # --help text is generated for you
