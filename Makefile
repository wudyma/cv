.PHONY: all examples resume.pdf cv.pdf cv-zh.pdf cv-short.pdf cv-short-zh.pdf coverletter.pdf test clean distclean sync check-cv proof-cv

LATEXMK = latexmk
PYTHON = python3

all: cv.pdf cv-zh.pdf cv-short.pdf cv-short-zh.pdf

sync:
	@if command -v bun >/dev/null || test -n "$$HOMEPAGE_DIR" || test -e ../homepage/lib/db/publications.json; then \
		bun run scripts/sync.ts; \
	else \
		test -s cv/data/site.json && test -s cv/publications.bib && echo "Using the included homepage snapshot."; \
	fi

check-cv: all
	uv run --no-cache --no-project python scripts/check-cv.py

proof-cv: check-cv
	uv run --no-cache --no-project python scripts/proof-cv.py

cv.pdf: entry = main
cv-zh.pdf: entry = main-zh
cv-short.pdf: entry = short
cv-short-zh.pdf: entry = short-zh
cv.pdf cv-zh.pdf cv-short.pdf cv-short-zh.pdf: sync
	mkdir -p dist
	cd cv && $(LATEXMK) -norc -lualatex -halt-on-error -interaction=nonstopmode -outdir=../build/$(@:.pdf=) $(entry).tex
	cp build/$(@:.pdf=)/$(entry).pdf dist/$@

examples:
	$(LATEXMK)

resume.pdf coverletter.pdf:
	$(LATEXMK) examples/$(@:.pdf=.tex)

test: examples
	$(LATEXMK) -outdir=build/tests tests/fixtures/*.tex
	$(PYTHON) tests/check_pdfs.py

clean:
	$(LATEXMK) -c

distclean:
	$(LATEXMK) -C
