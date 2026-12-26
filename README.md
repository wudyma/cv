# Zheng Ma · 马征

[![Compile PDFs](https://github.com/wudyma/cv/actions/workflows/main.yml/badge.svg?branch=main)](https://github.com/wudyma/cv/actions/workflows/main.yml)

Academic documents for [Zheng Ma](https://zheng-homepage.netlify.app/),
School of Mathematical Sciences, Shanghai Jiao Tong University.

| Edition | English | 中文 |
| --- | --- | --- |
| Full CV · 6 pages | [PDF](dist/cv.pdf) · [Source](cv/main.tex) | [PDF](dist/cv-zh.pdf) · [源文件](cv/main-zh.tex) |
| Selected CV · 2 pages | [PDF](dist/cv-short.pdf) · [Source](cv/short.tex) | [PDF](dist/cv-short-zh.pdf) · [源文件](cv/short-zh.tex) |
| Research statement · 5 pages | [PDF](dist/research-statement.pdf) · [Source](research-statement/main.tex) | — |
| Teaching statement · 2 pages | [PDF](dist/teaching-statement.pdf) · [Source](teaching-statement/main.tex) | — |

[代表作](dist/papers/papers.md) · [Build environment](docs/build-environment.md)

## Build and review

Run `make verify` to check a checkout without editing its data or published
PDFs. It builds all six documents under `build/` and compares them with
`dist/`. Use `make ci` for the same checks in Docker.

| Command | Result |
| --- | --- |
| `make` | Refresh all six PDFs in `dist/` |
| `make cvs` · `make statements` | Refresh one group |
| `make cv-short-zh.pdf` · `make research-statement.pdf` | Refresh one PDF by filename |
| `make test` · `make proof` | Refresh and check all six PDFs, with color and grayscale previews for `proof` |
| `make proof-cv` · `make proof-statements` | Check and preview just one group |
| `make check-sync` | Compare the data with a local homepage checkout without writing files |
| `make ci-offline` | Use an existing Docker image without network access |

Native builds use LuaLaTeX, latexmk and Noto CJK. A nearby homepage checkout
enables automatic data updates with Bun. Use `make SNAPSHOT=1` to keep the
bundled data. See the [build guide](docs/build-environment.md) for dependencies,
editor previews and CI outputs.

## Where to edit

| Directory | Contents |
| --- | --- |
| [cv/](cv/) | Full and selected bilingual entry points, CV layout and [sections](cv/contents/) |
| [research-statement/](research-statement/contents/) | One source per page, including [machine learning for kinetic equations](research-statement/contents/kinetic-ml.tex) |
| [teaching-statement/](teaching-statement/contents/) | Classroom and mentoring pages with a [computed interpolation figure](teaching-statement/interpolation.lua) |
| [shared/](shared/) | [Typography and navigation](shared/identity.tex), fonts, graphics, statement layout and [publication numbering](shared/records.lua) |
| [data/](data/) | Bilingual records, homepage snapshot and BibTeX bibliography |
| [scripts/](scripts/) | Homepage import, PDF checks and print previews |
| [dist/](dist/) | Published PDFs and selected papers |

## Update the documents

1. **Check the data.** `make sync` reads the local homepage at `../homepage`
   or `HOMEPAGE_DIR`. The [importer](scripts/sync.ts) also uses slide metadata
   from nearby `talks` and `teachings` checkouts when present. It only writes
   [site.json](data/site.json) and [publications.bib](data/publications.bib).
2. **Review the publications.** In [editions.json](data/editions.json), use
   homepage UUIDs for citation keys, Chinese titles and bibliographic corrections.
   The selected CVs include the homepage selection and first-page examples.
   The research statement uses `\papers{...}` for each page's references.
   Both retain the full CV's identifiers.
3. **Edit the text.** [academic.json](data/academic.json) holds research summaries,
   paper links and service records. Use `related` to connect a selection to a
   topic without adding a first-page link. Other [data files](data/) cover grants,
   courses and talks. Update the month in [cv/main.tex](cv/main.tex) or
   [shared/statement.tex](shared/statement.tex) as appropriate.
4. **Review the pages.** Run `make proof` and inspect `build/preview/`.
   Adjust CV page breaks in [publications.tex](cv/contents/publications.tex)
   and technical phrase wrapping in [publications.lua](cv/publications.lua).
   Include refreshed snapshots and PDFs with the relevant source changes.

## Attribution

Earlier versions used [Awesome CV](https://github.com/posquit0/Awesome-CV).
The [original class and examples](https://github.com/wudyma/cv/tree/bebce56becaca210a1ff48deb5cfe1a206e2f9f6/legacy/awesome-cv)
remain in the Git history under the [class license](LICENCE) and
[template license](https://creativecommons.org/licenses/by-sa/4.0/).
Please obtain permission before reusing personal document content.
