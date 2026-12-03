#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# history/: local commits that need tidying before they are shared
new_repo "$P/history"
put README.md "# Tool"; save "Initial commit" README.md
put parser.py "def prase(text):" "    return text.split()"; save "Add parser" parser.py
put test_parser.py "from parser import parse" "assert parse('a b') == ['a', 'b']"; save "Add tests for parser" test_parser.py
put parser.py "def parse(text):" "    return text.split()"; save "fix typo" parser.py
put debug.txt "print everything"; save "WIP" debug.txt
put formatter.py "def fmt(words):" "    return ' '.join(words)"; save "Add formatter" formatter.py
put formatter.py "def fmt(words):" "    if not words:" "        return ''" "    return ' '.join(words)"; save "Formatter: handle empty input" formatter.py
put docs.md "The formatter joins words."; save "Add formater docs" docs.md
put test_cli.py "import cli"; save "Add tests for CLI" test_cli.py
put cli.py "print('cli')"; save "Add CLI" cli.py
git rev-parse HEAD > "$STATE/history_top"

# autosquash/: a bug in an older commit
new_repo "$P/autosquash"
put README.md "# Auth"; save "Initial commit" README.md
put login.py "USERS = ['ada', 'grace']" "" "def login(user):" "    return user == 'admin'"; save "Add login" login.py
put logout.py "def logout(user):" "    return True"; save "Add logout" logout.py
put profile.py "def profile(user):" "    return {'name': user}"; save "Add profile" profile.py

# exec/: one commit broke the tests, and every later commit is broken too
new_repo "$P/exec"
put test.sh "python3 -B -c 'import calc; assert calc.add(2, 2) == 4'"
TAIL=("" "" "# More functions below." "# Keep them small." "# Keep them tested.")
put calc.py "def add(a, b):" "    return a + b" "${TAIL[@]}"
save "Add calc" calc.py test.sh
put calc.py "def add(a, b):" "    '''Add two numbers.'''" "    return a - b" "${TAIL[@]}"; save "Document add" calc.py
put README.md "# Calc"; save "Add README" README.md
put calc.py "def add(a, b):" "    '''Add two numbers.'''" "    return a - b" "${TAIL[@]}" "" "" "def sub(a, b):" "    return a - b"
save "Add sub" calc.py

# split/: one commit should have been two
new_repo "$P/split"
put README.md "# Letters"; save "Initial commit" README.md
put a.txt "a"; put b.txt "b"; save "Add a and b" a.txt b.txt
put c.txt "c"; save "Add c" c.txt

give_to_student
