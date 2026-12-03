# Solution: release day

```bash
cd ~/practice/10/lib
git describe                                  # v1.4.0-6-g...
git rev-list --count v1.4.0..main > ~/answers/10/q1

log=$(git log --reverse --format=%s v1.4.0..main)
{
    echo "## v1.5.0"
    echo
    echo "### Features"
    grep '^feat: ' <<< "$log" | sed 's/^feat: /- /'
    echo
    echo "### Fixes"
    grep '^fix: ' <<< "$log" | sed 's/^fix: /- /'
    echo
} > ../section.md
{ head -n2 CHANGELOG.md; cat ../section.md; tail -n +3 CHANGELOG.md; } > ../new.md
mv ../new.md CHANGELOG.md
cat CHANGELOG.md

echo 1.5.0 > VERSION
git add CHANGELOG.md VERSION
git commit -m "chore: release v1.5.0"
git tag -a v1.5.0 -m "Version 1.5.0"
git push origin main v1.5.0
git describe > ~/answers/10/q2                # v1.5.0
```
