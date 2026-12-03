# Build books from the LEARN.md files of each kata collection.
#
#   make books           all books in all formats (html, epub, pdf)
#   make html|epub|pdf   all books in one format
#   make git             one book in all formats (bash docker git linux make system-design)
#   make list            show which files go into each book, in order
#   make clean
#
# Needs pandoc; PDF also needs weasyprint.

BOOKS   := bash docker git linux make system-design
FORMATS := html epub pdf
OUT     := build/books

dir_bash          := bash_kata
dir_docker        := docker_kata
dir_git           := git_kata
dir_linux         := linux_kata
dir_make          := make_kata
dir_system-design := system-design-katas

title_bash          := Bash Scripting Katas
title_docker        := Docker Katas
title_git           := Git Katas
title_linux         := Linux Katas
title_make          := GNU Make Katas
title_system-design := System Design Katas

SOURCES  = tools/book/sources.sh
FILTER   = tools/book/book.lua
CSS      = tools/book/book.css
srcs     = $(shell $(SOURCES) $(dir_$(1)))

PANDOC   := pandoc
PANDOC_FLAGS = -f gfm -s --file-scope --toc --toc-depth=1 \
               --lua-filter=$(FILTER) --css=$(CSS) \
               -M title="$(title_$*)" -M lang=en

.PHONY: books $(FORMATS) $(BOOKS) list clean
.SECONDEXPANSION:

books: $(FORMATS)

$(FORMATS): %: $(foreach b,$(BOOKS),$(OUT)/$(b).%)

$(BOOKS): %: $(foreach f,$(FORMATS),$(OUT)/%.$(f))

DEPS = $$(call srcs,$$*) $(SOURCES) $(FILTER) $(CSS) | $(OUT)

$(OUT)/%.html: $(DEPS)
	$(PANDOC) $(PANDOC_FLAGS) --embed-resources -o $@ $(call srcs,$*)

$(OUT)/%.epub: $(DEPS)
	$(PANDOC) $(PANDOC_FLAGS) -o $@ $(call srcs,$*)

$(OUT)/%.pdf: $(DEPS)
	$(PANDOC) $(PANDOC_FLAGS) --pdf-engine=weasyprint -o $@ $(call srcs,$*)

$(OUT):
	mkdir -p $@

list:
	@$(foreach b,$(BOOKS),echo "== $(b): $(title_$(b))"; $(SOURCES) $(dir_$(b)) | sed 's/^/   /';)

clean:
	rm -rf $(OUT)
