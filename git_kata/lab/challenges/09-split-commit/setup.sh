#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/tool"
MID=("" "" "def tokens(text):" "    return text.split()" "" "" "def count(text):" "    return len(tokens(text))")
put parser.py "def parse(text):" "    first, rest = text.split(' ', 1)" "    return first, rest" "${MID[@]}"
put cli.py "import sys" "from parser import parse" "" "" "def main(argv):" "    print(parse(argv[1]))"
put README.md "tool" "====" "parses text.   usage:  python3 cli.py TEXT"
save "Initial commit" parser.py cli.py README.md
git rev-parse HEAD > "$STATE/base"

put parser.py "def parse(text):" "    if not text:" "        return '', ''" "    first, rest = text.split(' ', 1)" "    return first, rest" "${MID[@]}" "" "" "def describe(text, verbose=False):" "    if verbose:" "        return f'{count(text)} tokens: {tokens(text)}'" "    return str(count(text))"
put cli.py "import sys" "from parser import parse, describe" "" "" "def main(argv):" "    verbose = '--verbose' in argv" "    args = [a for a in argv[1:] if a != '--verbose']" "    print(parse(args[0]))" "    print(describe(args[0], verbose))"
put README.md "# tool" "" "Parses text." "" "Usage: \`python3 cli.py [--verbose] TEXT\`"
save "Big update" parser.py cli.py README.md
git rev-parse 'HEAD^{tree}' > "$STATE/tree"

give_to_student
