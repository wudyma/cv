CVS := cv cv-zh cv-short cv-short-zh
STATEMENTS := research-statement teaching-statement
DOCS := $(CVS) $(STATEMENTS)
PDFS := $(addsuffix .pdf,$(DOCS))
LATEXMK ?= latexmk
UV := uv run --no-cache --no-project python -B
IMAGE ?= zheng-cv:local
OUT ?= dist
CHECK := $(UV) scripts/check.py

.PHONY: all cvs statements $(PDFS) sync check-sync help clean distclean ci ci-offline image verify
.PHONY: test proof check-cv proof-cv check-statements proof-statements

all: cvs statements
cvs: $(addsuffix .pdf,$(CVS))
statements: $(addsuffix .pdf,$(STATEMENTS))

help:
	@echo "make [all|cvs|statements|<name>.pdf]   Refresh PDFs in dist/"
	@echo "make test / make proof                 Rebuild, check, optionally render previews"
	@echo "make verify / make ci                  Check against dist/ natively or in Docker"
	@echo "make ci-offline                        Run checks using the existing Docker image"
	@echo "make sync / make check-sync            Update or compare local homepage data"
	@echo "make clean / make distclean            Clear generated work under build/"

sync:
	@if [ "$(SNAPSHOT)" != 1 ] && { [ -n "$$HOMEPAGE_DIR" ] || [ -f ../homepage/lib/db/publications.json ]; }; then \
		bun run scripts/sync.ts; \
	else \
		test -s data/site.json && test -s data/publications.bib || { echo "Missing homepage snapshot in data/" >&2; exit 1; }; \
		echo "Using the included homepage snapshot."; \
	fi

check-sync:
	bun run scripts/sync.ts --check --require-site

cv.pdf:                 source := cv/main
cv-zh.pdf:              source := cv/main-zh
cv-short.pdf:           source := cv/short
cv-short-zh.pdf:        source := cv/short-zh
research-statement.pdf: source := research-statement/main
teaching-statement.pdf: source := teaching-statement/main

# One sync before any parallel builds. Each document gets its own latexmk state.
$(PDFS): sync
	@mkdir -p "$(OUT)"
	cd $(dir $(source)) && $(LATEXMK) -norc -lualatex -halt-on-error -interaction=nonstopmode -file-line-error \
		-outdir=../build/$(@:.pdf=) $(notdir $(source)).tex
	@cp build/$(@:.pdf=)/$(notdir $(source)).pdf "$(OUT)/$@"

test proof: all
check-cv proof-cv: cvs
check-statements proof-statements: statements
check-cv proof-cv: group := --group cv
check-statements proof-statements: group := --group statements
proof proof-cv proof-statements: preview := --preview
test proof check-cv proof-cv check-statements proof-statements:
	$(CHECK) --dir "$(OUT)" $(group) $(preview) $(if $(PUBLISHED_DIR),--compare "$(PUBLISHED_DIR)")

# Read the checked-in snapshot and leave the published files untouched.
verify:
	$(MAKE) proof SNAPSHOT=1 OUT=build/dist PUBLISHED_DIR=dist LATEXMK="$(LATEXMK) -g"

image:
	docker build --target cv --tag "$(IMAGE)" .

ci: image
ci ci-offline:
	mkdir -p build/ci
	docker run --pull=never --rm --network none --user "$$(id -u):$$(id -g)" \
		$(foreach path,Makefile .latexmkrc cv $(STATEMENTS) shared data scripts dist,--volume "$(CURDIR)/$(path):/doc/$(path):ro") \
		--volume "$(CURDIR)/build/ci:/doc/build" "$(IMAGE)" make verify

# Limit cleanup to known outputs. Keep release PDFs and manual comparisons.
clean:
	$(RM) -r $(addprefix build/,$(DOCS)) build/dist build/preview

distclean: clean
	$(RM) -r build/ci
