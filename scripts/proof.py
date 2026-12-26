"""Render the verified PDFs in color and grayscale, with optional contact sheets."""
import shutil
import subprocess
from pathlib import Path


def run(*args):
    subprocess.run(args, check=True)


def render(checked):
    out = Path("build/preview")
    gray = out / "gray"
    gray.mkdir(parents=True, exist_ok=True)
    sheets = {}

    def sheet(name, pages, columns, width):
        if shutil.which("montage"):
            run("montage", *pages, "-thumbnail", f"{width}x", "-tile", f"{columns}x",
                "-geometry", "+7+7", "-background", "#e3e4e9", out / f"{name}.png")

    for pdf, count in checked.items():
        name = pdf.stem
        run("pdftoppm", "-scale-to", "1300", "-png", pdf, out / name)
        run("gs", "-q", "-dSAFER", "-dBATCH", "-dNOPAUSE", "-dPDFSTOPONERROR",
            "-dTextAlphaBits=4", "-dGraphicsAlphaBits=4", "-sDEVICE=pnggray",
            "-r90", "-o", gray / f"{name}-%d.png", pdf)
        sheets[name] = [out / f"{name}-{i}.png" for i in range(1, count + 1)]
        print(f"{pdf} rendered in color and grayscale")

    if "cv" in sheets:
        sheet("profiles", [sheets["cv-zh"][0], sheets["cv"][0]], 2, 800)
        sheet("short-overview", sheets["cv-short-zh"] + sheets["cv-short"], 2, 650)
        sheet("full-overview", sheets["cv-zh"] + sheets["cv"], 3, 500)
        order = ["cv-zh", "cv-short-zh", "cv", "cv-short"]
        sheet("print-overview", [gray / page.name for key in order for page in sheets[key]], 4, 340)
    for name in ("research-statement", "teaching-statement"):
        if name in sheets:
            sheet(name + "-overview", sheets[name], len(sheets[name]), 460)
