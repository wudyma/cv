"""Check the four rendered CVs against the local bibliography and shared profile."""
import argparse
import json
import re
import subprocess
import unicodedata
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path


def read(*args):
    return subprocess.check_output(args, text=True, encoding="utf8")


def data(key):
    return json.loads(Path(f"cv/data/{key}.json").read_text(encoding="utf8"))


def norm(text):
    return re.sub(r"\W+", "", unicodedata.normalize("NFKC", text)).casefold()


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--compare", type=Path, help="Compare each rebuilt PDF with the published directory")
published = parser.parse_args().compare


def check_published(pdf):
    # Ignore build timestamps, PDF object numbers and random font subset tags.
    previous = published / Path(pdf).name
    assert previous.is_file(), f"Missing published PDF: {previous}"

    def contents(path):
        text = read("pdftotext", "-raw", path, "-")
        return [" ".join(page.split()) for page in text.split("\f")]

    def urls(path):
        return Counter(tuple(line.split()) for line in read("pdfinfo", "-url", path).splitlines()[1:])

    def fonts(path):
        return {line.split()[0].split("+")[-1] for line in read("pdffonts", path).splitlines()[2:]}

    for field, extract in [("text", contents), ("links", urls), ("fonts", fonts)]:
        assert extract(previous) == extract(pdf), f"{pdf}: {field} mismatch with {previous}. Rebuild with make."


site, profile = data("site"), data("academic")
examples = {key: name for topic in profile["topics"] for key, name in topic["links"]}
grants = [grant for org in data("grants") for grant in org["projects"]]
# The sync script writes a single field per line. Number papers within each type.
prefix = {"article": "J", "inproceedings": "C", "incollection": "B", "unpublished": "P"}
records = Path("cv/publications.bib").read_text(encoding="utf8").split("\n@")[1:]
counts = Counter()
papers = {}
for record in reversed(records):
    kind, key = record.splitlines()[0].rstrip(",").split("{")
    counts[kind] += 1
    fields = dict(re.findall(r"\n  (\w+)\s+= \{(.+)\}", record))
    papers[key] = dict(fields, label=f"{prefix[kind]}{counts[kind]:02}")
assert papers and examples.keys() <= papers.keys()


def check(short, zh):
    lang = "-zh" if zh else ""
    stem = ("cv-short" if short else "cv") + lang
    entry = ("short" if short else "main") + lang
    pdf = f"dist/{stem}.pdf"
    log = Path(f"build/{stem}/{entry}.log").read_text(encoding="utf8")
    assert not re.search(r"overfull|underfull|warning:|missing character|^!", log, re.M | re.I), stem
    pages = read("pdftotext", "-layout", pdf, "-").strip().split("\f")
    assert len(pages) == (2 if short else 6), (stem, len(pages))
    text = "\n".join(pages)
    assert "??" not in text and "\ufffd" not in text
    # A contact wrapping below the other two disturbs the header and the first-page fit.
    contacts = [site["email"], "zheng-homepage.netlify.app", site["github"].removeprefix("https://")]
    assert any(all(item in line for item in contacts) for line in pages[0].splitlines()), (stem, "contacts")
    # The three columns must read in sequence when copied, with the paper
    # links sharing one line visually even when a description wraps.
    profile_text = norm(read("pdftotext", "-raw", "-f", "1", "-l", "1", pdf, "-"))
    destinations = read("pdfinfo", "-dests", pdf)
    for topic in profile["topics"]:
        area = site["areas"][topic["area"]]
        paragraph = norm(area["name"][zh] + topic["description"][zh])
        assert paragraph in profile_text, (stem, topic["area"], "reading order")
        profile_text = profile_text.split(paragraph, 1)[1]
        assert re.search(rf'^\s*1\s+.*"topic\.{area["mark"]}"', destinations, re.M), (stem, topic["area"])
    assert any(all(venue in line for venue in examples.values()) for line in pages[0].splitlines()), (stem, "paper links")
    fonts = read("pdffonts", pdf).splitlines()[2:]
    assert fonts and all(f.split()[-5:-2] == ["yes"] * 3 for f in fonts), stem
    bbox = ET.fromstring(read("pdftotext", "-bbox-layout", pdf, "-"))
    for page in bbox.findall(".//{*}page"):
        assert abs(float(page.get("width")) - 595.28) < 1 and abs(float(page.get("height")) - 841.89) < 1
        for word in page.findall(".//{*}word"):
            assert 45 < float(word.get("xMin")) < float(word.get("xMax")) < 550, word.text
            assert 30 < float(word.get("yMin")) < float(word.get("yMax")) < 820, word.text
            assert float(word.get("yMax")) < 790 or float(word.get("yMin")) > 798, word.text

    # Compare the PDF outline with the visible titles and unchanged paper identifiers.
    xml = ET.fromstring(read("pdftohtml", "-xml", "-i", "-hidden", "-stdout", pdf))
    bookmarks = {}
    for item in xml.iter("item"):
        match = re.match(r"([JCPB]\d\d) (.+)", item.text or "")
        if match:
            label, title = match.groups()
            assert label not in bookmarks, label
            bookmarks[label] = (item.get("page"), title)
    shown = {p["label"]: p for k, p in papers.items()
             if not short or k in examples or p.get("selected") == "true"}
    content = "\n".join(pages[1:2 if short else 4])
    chunks = re.split(r"(?m)^([JCPB]\d\d)\s+", content)
    assert chunks[1::2] == list(bookmarks) and bookmarks.keys() == shown.keys(), stem
    urls = {line.split()[-1] for line in read("pdfinfo", "-url", pdf).splitlines()[1:]}
    assert {"mailto:" + site["email"], site["github"]} <= urls
    linked_text = {}
    for link in xml.iter("a"):
        linked_text.setdefault(link.get("href"), []).append("".join(link.itertext()))
    for label, block in zip(chunks[1::2], chunks[2::2]):
        p = shown[label]
        page, title = bookmarks[label]
        assert norm(title) == norm(p["titlezh" if zh else "title"]), (stem, label)
        assert label in pages[int(page) - 1]
        values = [p["title"], p["author"].replace(" and ", ", "), p.get("journal", p.get("booktitle", ""))]
        if zh:
            values.append(p["titlezh"])
        if "note" in p:
            values.append(p.get("notezh", "已录用") if zh else p["note"])
        for value in values:
            assert norm(value) in norm(block), (stem, label, value)
        # Catch title links that stop at a line break or include a neighboring access link.
        target = ("https://doi.org/" + p["doi"] if "doi" in p else
                  (p.get("urlzh") if zh else None) or p.get("url") or "https://arxiv.org/abs/" + p["eprint"])
        linked = norm(" ".join(linked_text.get(target, [])))
        assert norm(p["title"]) in linked and (not zh or norm(p["titlezh"]) in linked), (stem, label, target)
        for field, base in (("doi", "https://doi.org/"), ("eprint", "https://arxiv.org/abs/"),
                            ("pdfurl", ""), ("urlzh" if zh and "urlzh" in p else "url", "")):
            if field in p:
                assert base + p[field] in urls, (stem, label, field)

    navigation = ["1", "2"] if short else ["1", "2", "5", "6"]
    links = {}
    for page in xml.findall("page"):
        footer = []
        for line in page.findall("text"):
            for link in line.iter("a"):
                if ".html#" not in link.get("href"):
                    continue
                target = link.get("href").split("#")[-1]
                if int(line.get("top")) > 1190:
                    footer.append(target)
                else:
                    links["".join(link.itertext()).strip()] = target
        assert footer[-len(navigation):] == navigation, (stem, footer)
    for key, venue in examples.items():
        p = papers[key]
        caption = (venue + " " + p.get("year", "")).strip()
        assert any(name.startswith(caption) and dest == bookmarks[p["label"]][0]
                   for name, dest in links.items()), (stem, caption)
    assert links["DeepRTE"] == bookmarks[papers["DEEPRTE2026"]["label"]][0]
    assert set(site["software"].values()) <= urls
    assert all(url in urls for s in profile["service"] for year, url in s["years"])
    assert all((g["id"] in text) == (not short or g["role"] == "pi") for g in grants)
    if not short:
        assert all(s["nameZh" if zh else "name"] in text for s in site["students"])
        for kind in ["talks", "teachings"]:
            for row in site[kind].values():
                assert row["url"] in urls
                if kind == "talks":
                    assert pages[4].count(row["date"]) == 1
    if published:
        check_published(pdf)
    print(f"{pdf}  {len(pages)} pages, {len(shown)} works, {len(urls)} unique URLs, {len(fonts)} embedded fonts")
    return {url.replace(".app/zh", ".app") for url in urls}


for abridged in [False, True]:
    assert check(abridged, False) == check(abridged, True), "English and Chinese links differ"
