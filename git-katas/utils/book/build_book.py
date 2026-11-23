#!/usr/bin/env python3
"""Collect the guide and every kata into one markdown file for the book.

Order: LEARN.md (the Git guide), then the katas grouped like Overview.md,
then katas Overview.md does not list. Each kata chapter has its Learn
part and its task; the walkthroughs go to an appendix.

Usage: build_book.py <repo-root> <output.md>
       build_book.py --fix-toc <book.html>   (run on the pandoc output)
"""
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[-2]).resolve()
OUT = Path(sys.argv[-1])
SKIP_DIRS = {"docs", "images", "utils"}


def headings(text, shift):
    """Shift markdown headings by `shift` levels, leaving code blocks alone."""
    out, fence = [], False
    for line in text.splitlines():
        if line.lstrip().startswith("```"):
            fence = not fence
        m = None if fence else re.match(r"^(#{1,6})(\s.*)$", line)
        if m:
            line = "#" * min(6, len(m.group(1)) + shift) + m.group(2)
        out.append(line)
    return "\n".join(out)


def outside_code(text, fn):
    """Apply fn to the parts of text that are not code (fences or `spans`)."""
    parts = re.split(r"(```.*?```|`[^`\n]+`)", text, flags=re.S)
    return "".join(p if i % 2 else fn(p) for i, p in enumerate(parts))


def clean(text, base):
    def fix(t):
        # images: make the path absolute so WeasyPrint finds them
        def image(m):
            path = (base / m.group(2)).resolve()
            if not path.exists():
                return f"*[image: {m.group(1)}]*"
            return f"![{m.group(1)}]({path.as_uri()})"
        t = re.sub(r"!\[([^\]]*)\]\((?!https?:)([^)]+)\)", image, t)
        # local links are useless on paper: keep only the text
        t = re.sub(r"(?<!!)\[([^\]]+)\]\((?!https?:)[^)]*\)", r"\1", t)
        t = re.sub(r"</?(details|summary)>", "", t)
        return t
    return outside_code(text, fix)


def drop_front_matter(text):
    return re.sub(r"\A---\n.*?\n---\n", "", text, flags=re.S)


def sections(text):
    """[(level-2 heading or None, body)], code-fence aware."""
    out, head, buf, fence = [], None, [], False
    for line in text.splitlines():
        if line.lstrip().startswith("```"):
            fence = not fence
        if not fence and line.startswith("## "):
            out.append((head, "\n".join(buf)))
            head, buf = line[3:].strip(), []
        else:
            buf.append(line)
    out.append((head, "\n".join(buf)))
    return out


def title_of(text, name):
    for line in text.splitlines():
        m = re.match(r"#\s+(.*)", line)
        if m and m.group(1).strip().lower() != "gitkatas":
            title = re.sub(r"^Git [Kk]atas?:\s*", "", m.group(1).strip())
            return title[:1].upper() + title[1:]
    return name


def strip_title(text):
    """Drop the first level-1 heading (the chapter title replaces it)."""
    return re.sub(r"\A\s*(#\s+gitkatas\s*\n)?\s*#\s+.*\n", "", text, count=1, flags=re.I)


def kata_order():
    groups, seen = [], set()
    for line in (ROOT / "Overview.md").read_text().splitlines():
        if line.startswith("## "):
            groups.append((line[3:].strip(), []))
        for name in re.findall(r"\]\(([\w.-]+)/+README\.md\)", line):
            if name not in seen and (ROOT / name / "README.md").exists() and groups:
                groups[-1][1].append(name); seen.add(name)
    rest = sorted(d.name for d in ROOT.iterdir()
                  if d.is_dir() and d.name not in SKIP_DIRS | seen and (d / "README.md").exists())
    if rest:
        groups.append(("More katas", rest))
    return [(g, k) for g, k in groups if k]


def main():
    book, solutions = [], []
    guide = drop_front_matter((ROOT / "LEARN.md").read_text())
    book.append("# Git basics\n\n" + strip_title(clean(guide, ROOT)))

    n = 0
    for group, katas in kata_order():
        part = len(book)
        book.append("")
        names = []
        for name in katas:
            d = ROOT / name
            readme = drop_front_matter((d / "README.md").read_text())
            n += 1
            title = f"{n}. {title_of(readme, name)}"
            names.append(title)
            chapter = [f"# {title}\n\nKata folder: `{name}/`"]
            if (d / "LEARN.md").exists():
                learn = strip_title(clean((d / "LEARN.md").read_text(), d))
                learn = re.sub(r"\A\s*The ideas and commands behind this kata\..*?\n\n", "", learn, flags=re.S)
                chapter.append("## Learn\n\n" + headings(learn, 1))
            task, walk = [], None
            for head, body in sections(strip_title(readme)):
                if head == "Learn":
                    continue
                if head == "Workflow walkthrough":
                    walk = body
                    continue
                task.append(body if head is None else f"## {head}\n{body}")
            chapter.append("## Task\n\n" + headings(clean("\n".join(task), d), 1))
            book.append("\n\n".join(chapter))
            if walk:
                solutions.append(f"## {title}\n\n" + headings(clean(walk, d), 1))
        book[part] = f"# {group}\n\n" + "\n".join(f"- {t}" for t in names)
    if solutions:
        book.append("# Solutions\n\nStep-by-step walkthroughs for every kata. "
                    "Try the kata first.\n\n" + "\n\n".join(solutions))
    OUT.write_text("\n\n".join(book) + "\n")


def fix_toc(html_file):
    """Keep the sections of the guide in the contents, but list only the
    chapter titles for katas and solutions."""
    html = Path(html_file).read_text()
    start, end = html.index('<nav id="TOC"'), html.index("</nav>")
    toc = html[start:end]
    # each kata: drop its "Learn" / "Task" sub-list
    toc = re.sub(r"\n<ul>\n(<li><a [^>]*>(Learn|Task)</a></li>\n)+</ul>", "", toc)
    # solutions: drop the list of every kata again
    toc = re.sub(r"(>Solutions</a>)\s*<ul>.*?</ul>", r"\1", toc, flags=re.S)
    Path(html_file).write_text(html[:start] + toc + html[end:])


if sys.argv[1] == "--fix-toc":
    fix_toc(sys.argv[2])
else:
    main()
