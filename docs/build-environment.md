# Building the academic CV

## Reproduce GitHub Actions

Run `make ci` from the repository root with Make and Docker installed. The first
build downloads TeX Live, uv and Debian packages. Compilation and verification
then run without network access, using the committed bibliography and homepage
snapshot. The container mounts the sources and published documents read-only.

| Local output | GitHub artifact | Contents |
| --- | --- | --- |
| `build/ci/dist/` | `academic-cv` | Four verified PDFs |
| `build/ci/cv*/` | `cv-diagnostics` | Available LuaLaTeX logs |
| `build/ci/preview/` | `cv-diagnostics` | Color and grayscale pages and comparison sheets |

The [workflow](../.github/workflows/main.yml) runs on pushes to `main`, pull
requests and manual dispatch. It saves available diagnostics for 14 days,
including after failed builds. It does not publish to the homepage.

The [checks](../scripts/check-cv.py) validate page counts, margins, embedded
fonts, reading order, author order, titles, links, bookmarks and grant roles.
CI also compares the embedded typefaces and each page's text and URL targets
with the PDFs in `dist/`. Timestamps and font subset identifiers may vary. Review the
rendered pages for changes in spacing, color and typography.

## Native builds

Use TeX Live 2026 with LuaLaTeX, latexmk, citeproc-lua, CTeX, LuaTeX-ja,
Libertinus Serif and STIX Two Text. Install Noto Serif CJK SC and Noto Sans CJK SC
for the published Chinese layout. Fandol is available as a fallback.
The [bundled fonts](../cv/fonts/) include Source Sans Pro 3.006 Regular and
Semibold to keep publication titles consistent across TeX Live releases.

| Task | Additional tools |
| --- | --- |
| Read data from a local homepage checkout | Bun |
| Run `make test` | uv, Python 3 and Poppler utilities |
| Run `make proof-cv` | The test tools plus Ghostscript and optional ImageMagick for contact sheets |
| Build the statements | LuaLaTeX with unicode-math, Libertinus Math and TikZ |

Run `make` to refresh `dist/`. For editor previews, `latexmk` uses the
[shared configuration](../.latexmkrc) and writes to `aux/` beside the source.
From the repository root, bare `latexmk` builds the four CVs from the snapshot.
The VS Code LaTeX Workshop recipe runs it on the active document.

Run `make statements` to refresh both published statements. For just one,
run `make research-statement.pdf` or `make teaching-statement.pdf`. Keep the
[shared CV files](../cv/) alongside both source directories. LuaLaTeX reads
the bibliography and homepage snapshot directly. For editor previews, run
either command from the repository root.

```sh
latexmk research-statement/main.tex
latexmk teaching-statement/main.tex
```

`make clean` clears the native CV and statement build directories. `make distclean`
also clears the isolated CI outputs and preview directory. Both keep `dist/`.

## Environment updates

The [Dockerfile](../Dockerfile) pins the TeX Live and uv images by digest
and installs packages from a signed, dated Debian snapshot. The development
container extends the same build environment with editor tools.

When updating a base image, check the supported architectures, Debian suite
and snapshot date together. After changing any pin, run `make ci`, inspect
the contact sheets and verify that the Chinese and English titles still fit.
Dependabot checks workflow actions daily and Docker images weekly.
