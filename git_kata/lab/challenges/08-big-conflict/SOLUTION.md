# Solution: the big merge

```bash
cd ~/practice/08/app
export GIT_EDITOR=true
git merge release/2.0 || true
git status --short
```

```text
UU CHANGES.md
UU app/config.py
R  app/utils.py -> app/helpers.py
DU app/legacy.py
UU app/main.py
```

```bash
cat app/helpers.py                   # already merged: fixed slugify + shout

printf 'VERSION = "2.0"\nTIMEOUT = 30\nRETRIES = 3\n' > app/config.py

cat > app/main.py <<'PY'
from app.helpers import slugify
from app.config import VERSION


def run():
    return slugify("Hello World"), VERSION
PY

cat > CHANGES.md <<'MD'
# Changes

- 2.0: helpers module, longer timeout
- 1.1: slugify handles extra spaces, retries
- 1.0: first release
MD

git rm -q app/legacy.py
git add app/config.py app/main.py CHANGES.md

python3 -B -c 'from app.main import run; from app.helpers import shout; print(run(), shout("ok"))'
git commit --no-edit
git log --oneline --graph -4
```
