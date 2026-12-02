# Build the Linux Exercise Book: every LEARN.md guide (exercises, then
# challenges) plus the reference sheets, as one PDF.
#
#   make pdf      build Linux_Exercise_Book.pdf
#   make clean    remove the build directory
#
# Needs pandoc and weasyprint.

PDF       := Linux_Exercise_Book.pdf
BUILD     := book/build
CSS       := book/book.css
EXERCISES := $(sort $(wildcard lab/exercises/*/LEARN.md))
CHALLENGE := $(sort $(wildcard lab/challenges/*/LEARN.md))
REFERENCE := $(sort $(wildcard reference/*.md))
SOURCES   := $(EXERCISES) $(CHALLENGE) $(REFERENCE)
FIRST     := $(firstword $(subst -, ,$(notdir $(patsubst %/LEARN.md,%,$(firstword $(EXERCISES))))))
LAST      := $(firstword $(subst -, ,$(notdir $(patsubst %/LEARN.md,%,$(lastword $(EXERCISES))))))

.PHONY: pdf clean
.DEFAULT_GOAL := pdf

pdf: $(PDF)

# Each guide's first line "# Learn: topic" becomes "# e01 · topic" (or
# "# Challenge 01 · topic"), so the contents list reads like a book.
$(BUILD)/book.md: $(SOURCES) Makefile
	@mkdir -p $(BUILD)
	@{ \
	  printf '# Part I · Exercises {.part .unnumbered}\n\n'; \
	  for f in $(EXERCISES); do \
	    id=$$(basename $$(dirname $$f) | cut -d- -f1); \
	    sed "1s/^# Learn: /# $$id · /" $$f; printf '\n\n'; \
	  done; \
	  printf '# Part II · Challenges {.part .unnumbered}\n\n'; \
	  for f in $(CHALLENGE); do \
	    id=$$(basename $$(dirname $$f) | cut -d- -f1); \
	    sed "1s/^# Learn: /# Challenge $$id · /" $$f; printf '\n\n'; \
	  done; \
	  printf '# Appendix · Reference {.part .unnumbered}\n\n'; \
	  for f in $(REFERENCE); do cat $$f; printf '\n\n'; done; \
	} > $@

$(BUILD)/book.html: $(BUILD)/book.md $(CSS)
	pandoc $< -f markdown -t html5 --standalone --toc --toc-depth=2 \
	  --css=$(abspath $(CSS)) --metadata title="Linux Exercise Book" \
	  --metadata subtitle="Learn guides for exercises $(FIRST)–$(LAST), challenges and reference" \
	  --metadata date="Linux Kata · $$(date +%F)" -o $@

$(PDF): $(BUILD)/book.html
	weasyprint $< $@
	@echo "Built $@ ($$(pdfinfo $@ 2>/dev/null | awk '/^Pages/{print $$2}') pages)"

clean:
	rm -rf $(BUILD)
