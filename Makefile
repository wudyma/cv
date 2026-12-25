CVS := cv cv-zh cv-short cv-short-zh
PDFS := $(addsuffix .pdf,$(CVS))
LATEXMK ?= latexmk
UV := uv run --no-cache --no-project python
IMAGE ?= zheng-cv:local

.PHONY: all $(PDFS) sync check-cv test proof-cv ci clean distclean

all: $(PDFS)

sync:
	@if command -v bun >/dev/null || test -n "$$HOMEPAGE_DIR" || test -e ../homepage/lib/db/publications.json; then \
		bun run scripts/sync.ts; \
	else \
		test -s cv/data/site.json && test -s cv/publications.bib && echo "Using the included homepage snapshot."; \
	fi

check-cv: all
	$(UV) scripts/check-cv.py $(if $(PUBLISHED_DIR),--compare "$(PUBLISHED_DIR)")

test: check-cv

proof-cv: test
	$(UV) scripts/proof-cv.py

# Use the same isolated build locally and on GitHub. Only staging and build
# directories are writable, and a checked-in PDF cannot stand in for a build.
ci:
	docker build --target cv --tag "$(IMAGE)" .
	mkdir -p build/ci/dist
	docker run --rm --network none --user "$$(id -u):$$(id -g)" \
		--volume "$(CURDIR)/Makefile:/doc/Makefile:ro" \
		--volume "$(CURDIR)/cv:/doc/cv:ro" \
		--volume "$(CURDIR)/scripts:/doc/scripts:ro" \
		--volume "$(CURDIR)/dist:/doc/published:ro" \
		--volume "$(CURDIR)/build/ci:/doc/build" \
		--volume "$(CURDIR)/build/ci/dist:/doc/dist" \
		"$(IMAGE)" make proof-cv LATEXMK="latexmk -g" PUBLISHED_DIR=/doc/published

cv.pdf: entry = main
cv-zh.pdf: entry = main-zh
cv-short.pdf: entry = short
cv-short-zh.pdf: entry = short-zh
$(PDFS): sync
	mkdir -p dist
	cd cv && $(LATEXMK) -norc -lualatex -halt-on-error -interaction=nonstopmode -outdir=../build/$(@:.pdf=) $(entry).tex
	cp build/$(@:.pdf=)/$(entry).pdf dist/$@

# Never remove published documents or unrelated work under build/.
clean:
	$(RM) -r $(addprefix build/,$(CVS))

distclean: clean
	$(RM) -r build/ci build/preview
