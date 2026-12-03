#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/app"
PAD=("" "" "# More helpers below." "# Keep them pure." "# Keep them tested.")
put app/__init__.py ""
put app/config.py 'VERSION = "1.0"' 'TIMEOUT = 10'
put app/utils.py 'def slugify(text):' '    return text.lower().replace(" ", "-")' "${PAD[@]}"
put app/legacy.py 'def old_slug(text):' '    return text.replace(" ", "_")'
put app/main.py 'from app.utils import slugify' 'from app.legacy import old_slug' 'from app.config import VERSION' '' '' 'def run():' '    return slugify("Hello World"), VERSION'
put CHANGES.md "# Changes" "" "- 1.0: first release"
save "Release 1.0" app CHANGES.md

git switch -q -c release/2.0
put app/config.py 'VERSION = "2.0"' 'TIMEOUT = 30'
git mv app/utils.py app/helpers.py
put app/helpers.py 'def slugify(text):' '    return text.lower().replace(" ", "-")' "${PAD[@]}" '' '' 'def shout(text):' '    return text.upper() + "!"'
put app/legacy.py 'def old_slug(text):' '    return text.strip().replace(" ", "_")'
put app/main.py 'from app.helpers import slugify' 'from app.legacy import old_slug' 'from app.config import VERSION' '' '' 'def run():' '    return slugify("Hello World"), VERSION'
put CHANGES.md "# Changes" "" "- 2.0: helpers module, longer timeout" "- 1.0: first release"
git add -A; commit "Prepare 2.0"
git rev-parse HEAD > "$STATE/release"

git switch -q main
put app/config.py 'VERSION = "1.1"' 'TIMEOUT = 10' 'RETRIES = 3'
put app/utils.py 'def slugify(text):' '    return "-".join(text.lower().split())' "${PAD[@]}"
git rm -q app/legacy.py
put app/main.py 'from app.utils import slugify' 'from app.config import VERSION' '' '' 'def run():' '    return slugify("Hello World"), VERSION'
put CHANGES.md "# Changes" "" "- 1.1: slugify handles extra spaces, retries" "- 1.0: first release"
git add -A; commit "Release 1.1"
git rev-parse HEAD > "$STATE/main"

give_to_student
