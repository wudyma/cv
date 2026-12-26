# Zheng Ma · 马征

[![Compile PDFs](https://github.com/wudyma/cv/actions/workflows/main.yml/badge.svg?branch=main)](https://github.com/wudyma/cv/actions/workflows/main.yml)

Academic documents for [Zheng Ma](https://zheng-homepage.netlify.app/),
School of Mathematical Sciences, Shanghai Jiao Tong University.

| Edition | English | 中文 |
| --- | --- | --- |
| Full CV · 6 pages | [PDF](dist/cv.pdf) · [Source](cv/main.tex) | [PDF](dist/cv-zh.pdf) · [源文件](cv/main-zh.tex) |
| Selected CV · 2 pages | [PDF](dist/cv-short.pdf) · [Source](cv/short.tex) | [PDF](dist/cv-short-zh.pdf) · [源文件](cv/short-zh.tex) |

[Research statement](dist/research-statement.pdf) · [Source](research-statement/main.tex)<br>
[Teaching statement](dist/teaching-statement.pdf) · [Source](teaching-statement/main.tex)<br>
[代表作](dist/papers/papers.md)

## Build and check

With Docker installed, run `make ci` to reproduce the GitHub Actions build.
It compiles the four CVs from the included data, checks their contents and
compares them with the published PDFs. The outputs stay in `build/ci/`.

For a native build, install TeX Live with LuaLaTeX and latexmk, and the
Noto CJK fonts. See the [build guide](docs/build-environment.md) for the
verification tools, editor setup and manual statement builds.

| Command | Result |
| --- | --- |
| `make` | Build all four PDFs in `dist/` |
| `make statements` | Build the English research and teaching statements in `dist/` |
| `make cv-short-zh.pdf` | Build a single edition using its output filename |
| `make test` or `make check-cv` | Build and check pagination, typography, bibliography, bookmarks, links and margins |
| `make proof-cv` | Run the checks and render color and grayscale previews in `build/preview/` |
| `make ci` | Check an isolated build against `dist/` without modifying published files |

## Update the statements

The two statements and the CVs share [fonts, colors and navigation](cv/identity.tex).
The [research statement](research-statement/contents/) uses citation keys from
[publications.bib](cv/publications.bib) to list selected work on the relevant
page with the same identifiers as the CV. The [teaching statement](teaching-statement/main.tex)
uses the local course links and [plots the interpolation example](teaching-statement/interpolation.lua)
directly from the two sets of nodes. Run `make statements` after updating the CV data.

## Update the CVs

1. **Sync the homepage data.** With Bun and a checkout at `../homepage`,
   `make` reads the local website data before compiling. Set `HOMEPAGE_DIR`
   to choose a different checkout. Run
   `bun run scripts/sync.ts --check --require-site` for a read-only comparison.
   The [sync script](scripts/sync.ts) also reads slide metadata from adjacent
   `talks` and `teachings` repositories when available. It writes only
   [site.json](cv/data/site.json) and [publications.bib](cv/publications.bib)
   in this repository. A standalone checkout uses those snapshots directly.
2. **Review the publications.** Use homepage UUIDs in
   [editions.json](cv/data/editions.json) for stable citation keys, Chinese
   titles and bibliographic corrections. A diamond marks homepage selections.
   The short editions include those papers and the works cited on page one,
   keeping the full CV identifiers.
3. **Edit the shared content.** [academic.json](cv/data/academic.json) holds
   bilingual research summaries, paper links and service records. Use
   `related` to connect a selection to a topic without adding a first-page
   link. The other [data files](cv/data/) cover grants, courses and talks.
   Appointments, education and awards live in [contents](cv/contents/).
   Set the revision month in [main.tex](cv/main.tex).
4. **Check the printed pages.** Run `make proof-cv` and inspect the previews.
   Adjust the paper split and title styles in
   [publications.tex](cv/contents/publications.tex). Keep technical names
   together in [publications.lua](cv/publications.lua) to preserve the
   original spelling in the bibliography and bookmarks. Include updated
   snapshots and PDFs with the source changes.

## Attribution

Earlier versions used [Awesome CV](https://github.com/posquit0/Awesome-CV).
The [original class and examples](https://github.com/wudyma/cv/tree/bebce56becaca210a1ff48deb5cfe1a206e2f9f6/legacy/awesome-cv)
remain in the Git history under the [class license](LICENCE) and
[template license](https://creativecommons.org/licenses/by-sa/4.0/).
Please obtain permission before reusing personal document content.
