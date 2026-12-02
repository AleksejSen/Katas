#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir -p site/css site/cache/img site/uploads/cache site/docs
echo '<h1>home</h1>' > site/index.html
echo 'body{}' > site/css/main.css
echo 'cached' > site/cache/page.html
echo 'img' > site/cache/img/a.png
echo 'thumb' > site/uploads/cache/t.png
echo 'photo' > site/uploads/photo.jpg
echo 'tmp' > site/docs/draft.tmp
echo 'guide' > "site/docs/user guide.txt"
starter backup.sh "backup.sh [-n KEEP] SRC DEST - see: kata task 2"

give_to_student
