"""Render the four CVs from dist/ at page and contact-sheet scales."""
import shutil
import subprocess
from pathlib import Path

out = Path("build/preview")
out.mkdir(parents=True, exist_ok=True)
gray = out / "gray"
gray.mkdir(exist_ok=True)
sheets = {}


def run(*args):
    subprocess.run(args, check=True)


def sheet(name, pages, columns, width):
    if shutil.which("montage"):
        run("montage", *pages, "-thumbnail", f"{width}x", "-tile", f"{columns}x",
            "-geometry", "+7+7", "-background", "#e3e4e9", out / f"{name}.png")


for stem, entry, count in (("cv", "main", 6), ("cv-zh", "main-zh", 6),
                           ("cv-short", "short", 2), ("cv-short-zh", "short-zh", 2)):
    pdf = Path("dist") / f"{stem}.pdf"
    run("pdftoppm", "-scale-to", "1300", "-png", pdf, out / entry)
    run("gs", "-q", "-dSAFER", "-dBATCH", "-dNOPAUSE", "-dPDFSTOPONERROR",
        "-dTextAlphaBits=4", "-dGraphicsAlphaBits=4", "-sDEVICE=pnggray",
        "-r90", "-o", gray / f"{entry}-%d.png", pdf)
    sheets[entry] = [out / f"{entry}-{i}.png" for i in range(1, count + 1)]
    print(f"{pdf} rendered in color and grayscale")

sheet("profiles", [sheets["main-zh"][0], sheets["main"][0]], 2, 800)
sheet("short-overview", sheets["short-zh"] + sheets["short"], 2, 650)
sheet("full-overview", sheets["main-zh"] + sheets["main"], 3, 500)
order = ["main-zh", "short-zh", "main", "short"]
sheet("print-overview", [gray / page.name for key in order for page in sheets[key]], 4, 340)
