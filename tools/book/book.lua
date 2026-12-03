-- Pandoc filter that turns per-kata LEARN.md files into book chapters.

-- "# Learn: Bisect" -> "# Bisect"
function Header(h)
  if h.level == 1 and h.content[1] and h.content[1].text == "Learn:" then
    h.content:remove(1)
    if h.content[1] and h.content[1].t == "Space" then h.content:remove(1) end
  end
  return h
end

-- Drop the "The ideas behind this kata. The task is in README.md ..." line:
-- it only points at files that are not in the book.
function Para(p)
  local text = pandoc.utils.stringify(p)
  if text:match("^The ideas behind this kata%.")
     or text:match("^The ideas and commands behind this kata%.") then
    return {}
  end
end

-- Links to other files in the repo do not work in a book: keep the text.
function Link(l)
  if not l.target:match("^%a[%w+.-]*:") and not l.target:match("^#") then
    return l.content
  end
end
