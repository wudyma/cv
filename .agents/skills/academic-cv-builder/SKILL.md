---
name: academic-cv-builder
description: Maintain, redesign and proof the English and Chinese LuaLaTeX academic CV in this repository. Use for 学术简历, two-page selections, CV publication updates, homepage data or matching the four rendered PDFs. For unrelated documents use the general LaTeX workflow.
license: MIT
---

# Bilingual academic CV

Work from the repository root. Read the current build section in README.md and inspect the latest PDF for each affected language before editing. For a visual change, preserve the previous PDF in a fresh directory under build/ so you can compare the same page at the same scale.

## Choose the source

- For design changes start with cv/academic.sty, cv/contents/experience.tex and cv/contents/publications.tex. The wordmark is a font, the small marks use cv/seal.lua and the header curve uses cv/orbit.lua. Use the shared templates and retain selectable text.
- cv/main.tex controls section order and revision. The other entry files select language or length. Edit an entry once in the shared content or data. The full CVs are six A4 pages and the selected CVs two unless the brief changes.
- When editing records, check the data paths in the README. The sync script regenerates cv/publications.bib and cv/data/site.json from the local homepage when available. For a read-only comparison use `bun run scripts/sync.ts --check --require-site`. A standalone checkout can use the bundled snapshot.
- When tailoring content to a specific role, consult [the academic CV guide](references/academic-cv-guide.md) selectively. Its examples illustrate structure only. Use the person's verified records, preserve author order and distinguish acceptance, online publication and issue dates. Keep Chinese reading titles alongside original titles. The short CV uses full-list identifiers and only PI grants.

## Review the rendered editions

Run `make proof-cv` after a layout change. It runs the shared LuaLaTeX build and checks before rendering color and grayscale pages in build/preview/. The build refreshes the two generated data files when sibling sources exist. For offline work without sibling repositories use the same command. For checking existing output without rebuilding, run these commands from the project root.

```bash
uv run --no-cache --no-project python scripts/check-cv.py
uv run --no-cache --no-project python scripts/proof-cv.py
```

1. Compare the two profiles at normal size. Check name and orbit balance, one-line contact details, aligned topic marks and unclipped dates.
2. Read the densest publication pages at actual size. Check that adjacent articles remain distinct, technical phrases wrap cleanly, and resource links align with the final line of each title. A mid-title link can look fine and still interrupt text selection. Check the extracted title and its clickable destination.
3. On grants and teaching pages, follow one date across to its project, course or event. Inspect the bottom entry and footer on every page. Check that print still distinguishes selected papers without relying on color.
4. If material overflows, check for a new entry, a longer translation or a font substitution first. Adjust local grouping or spacing before changing global font sizes. Preserve substantive records when the task is visual.
5. Rebuild affected editions after fixes. Deliver the requested PDFs from dist/ with an up-to-date PNG preview. If providing an archive, include Lua helpers, data and font licenses and test a clean extraction.

The content reference is adapted from [ResumeSkills at 74ae19e](https://github.com/Paramchoudhary/ResumeSkills/tree/74ae19e7c62b0516d1c298328e5544976c12da5d/skills/academic-cv-builder). The instructions above describe this repository's LuaLaTeX workflow.
