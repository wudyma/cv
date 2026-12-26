# Building the CVs and statements

## Choose an operation

Run Make from the repository root. Each document has its own `build/<name>/`
directory for the LuaLaTeX log, auxiliary files and intermediate PDF.
`latexmk` tracks changes to the shared TeX, Lua, JSON and BibTeX files.
`make -j2` builds up to two documents at a time after a single data sync.

| Goal | Command | PDF output | Data source |
| --- | --- | --- | --- |
| Check the published files locally | `make verify` | `build/dist/` | Included snapshot |
| Reproduce GitHub Actions | `make ci` | `build/ci/dist/` | Included snapshot |
| Reuse the local Docker image offline | `make ci-offline` | `build/ci/dist/` | Included snapshot |
| Update all PDFs | `make` | `dist/` | Local homepage if present |
| Update, check and render previews | `make proof` | `dist/` | Local homepage if present |
| Update a single PDF from the snapshot | `make teaching-statement.pdf SNAPSHOT=1` | `dist/` | Included snapshot |

Use `make check-sync` to compare with a local homepage without writing any files.
`make sync` refreshes the two generated files in [data/](../data/). Set
`HOMEPAGE_DIR` to select another local checkout. `SNAPSHOT=1` skips the sync
even when a checkout is available.

## Validation and previews

`make test` rebuilds and checks the six PDFs. `make check-cv` and
`make check-statements` cover just one group. `make proof`, `make proof-cv`
and `make proof-statements` add [previews](../scripts/proof.py) under
`build/preview/`, including grayscale pages in `gray/`. The PDF stem and page
number identify each preview, for example `research-statement-2.png`.

The [checks](../scripts/check.py) cover compiler diagnostics, A4 page counts,
margins, embedded fonts, bookmarks and footer navigation. CV checks include
reading order, bilingual links, author order and grant roles. Each statement
has one source file per page. Its citations, software and course links are
checked against the shared records on that page.

`make verify` forces a rebuild and compares page text, URL targets and font
names with `dist/`. It also compares RGB renders at 1280 pixels on the long
edge. A mean absolute difference above 0.05 on the 0–255 scale fails the
page, allowing small changes in antialiasing. Review the reported page before
refreshing the published copy. Timestamps and font subset tags can vary.

## Native environment

Use TeX Live 2026 with LuaLaTeX, latexmk, citeproc-lua, CTeX, LuaTeX-ja,
Libertinus Serif and Math, STIX Two Text, unicode-math and TikZ. Install
Noto Serif CJK SC and Noto Sans CJK SC for the published layout. Fandol is a
fallback for draft builds. The [bundled fonts](../shared/fonts/) include
Source Sans Pro 3.006 Regular and Semibold. Preserve the `fonts` and
`.latexmkrc` symlinks in each document directory when copying the project.

| Task | Additional tools |
| --- | --- |
| Read a local homepage checkout | Bun |
| Check PDFs | uv, Python 3.10 or newer and Poppler utilities |
| Render previews or run `make verify` | The check tools plus Ghostscript and optional ImageMagick for contact sheets |

For editor previews, run `latexmk` from the root for all six documents or
`latexmk research-statement/main.tex` for one. The [shared configuration](../.latexmkrc)
writes to `aux/` beside each source. VS Code's LaTeX Workshop recipe runs
on the active document.

`make clean` removes the six native build directories, `build/dist/` and
`build/preview/`. `make distclean` also removes `build/ci/`. Both preserve
`dist/` and manual comparisons elsewhere under `build/`.

## Docker and GitHub Actions

With Make and Docker installed, `make ci` builds the [pinned image](../Dockerfile)
and runs `make verify` in a container. Sources and published PDFs are mounted
read-only. Only `build/ci/` receives generated files. The image build needs
network access to fetch missing base images and Debian packages. Compilation
and verification run offline. `make ci-offline` requires a previously built
`zheng-cv:local` image and never pulls or rebuilds it.

| Local output | GitHub artifact | Contents |
| --- | --- | --- |
| `build/ci/dist/` | `academic-cv` | Four CVs and two statements |
| `build/ci/*/*.log` | `cv-diagnostics` | Available LuaLaTeX logs |
| `build/ci/preview/` | `cv-diagnostics` | Color and grayscale pages and comparison sheets |

The [workflow](../.github/workflows/main.yml) runs for pushes to `main`, pull
requests and manual dispatch. It keeps available diagnostics for 14 days,
including after failed builds. Publishing to the homepage is a separate step.

The [development container](../.devcontainer/devcontainer.json) extends the
build image with editor tools. When updating an image pin, check supported
architectures, Debian suite and snapshot date together. Run `make ci` and
inspect the previews after changing the image. Dependabot checks actions
daily and Docker images weekly.
