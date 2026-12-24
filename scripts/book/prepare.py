"""Copy the book pages into a build folder and fix their links for pandoc.

The book has the pages of the site nav, in nav order, without the pages in
EXCLUDE. Pandoc combines the files with --file-scope, which turns a link to
"notes/a.md#part" into a link inside the book. This script makes every link
match that form:

- a link to another book page gets a path from the repo root, and a link to
  the page itself points to the {#page} id on the page's first heading;
- a link to a site page that the book leaves out becomes a site URL;
- a link to any other repo file becomes a GitHub URL.

Usage: python3 prepare.py OUT_DIR  (prints the copied files in book order)
"""

import posixpath
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MKDOCS = (ROOT / "mkdocs.yml").read_text(encoding="utf-8")


def setting(name):
    return re.search(rf"^{name}:\s*(\S+)", MKDOCS, re.M).group(1).rstrip("/")


SITE_URL = setting("site_url") + "/"
REPO_URL = setting("repo_url") + "/blob/main/"
EXCLUDE = {"notes/_template.md", "notes/download.md"}

NAV_ENTRY = re.compile(r"^\s*-\s+.*?:\s+(\S+\.md)\s*$")
LINK = re.compile(r"\]\(([^)\s]+)\)")
FENCE = re.compile(r"^\s*(```|~~~)")


def nav_pages():
    pages = []
    for line in MKDOCS.splitlines():
        match = NAV_ENTRY.match(line)
        if match:
            pages.append(match.group(1))
    return pages


def source_path(page):
    # The site builds index.md from README.md (see scripts/build-docs.sh).
    return "README.md" if page == "index.md" else page


def rewrite_link(target, page_dir, book_paths):
    if re.match(r"^[a-z][a-z0-9+.-]*:", target) or target.startswith("#"):
        return target
    path, _, fragment = target.partition("#")
    resolved = posixpath.normpath(posixpath.join(page_dir, path))
    if resolved in book_paths:
        return f"{resolved}#{fragment or 'page'}"
    if resolved in EXCLUDE:
        return SITE_URL + resolved.removesuffix(".md") + "/" + (f"#{fragment}" if fragment else "")
    return REPO_URL + resolved + (f"#{fragment}" if fragment else "")


def prepare(page, book_paths):
    source = source_path(page)
    page_dir = posixpath.dirname(source)
    lines = (ROOT / source).read_text(encoding="utf-8").splitlines()
    out, in_code, has_id = [], False, False
    for line in lines:
        if FENCE.match(line):
            in_code = not in_code
        elif not in_code:
            if not has_id and line.startswith("# "):
                line, has_id = f"{line} {{#page}}", True
            line = LINK.sub(
                lambda m: f"]({rewrite_link(m.group(1), page_dir, book_paths)})",
                line,
            )
        out.append(line)
    if not has_id:
        sys.exit(f"{source}: no '# ' heading for the page id")
    return source, "\n".join(out) + "\n"


def main():
    out_dir = Path(sys.argv[1])
    pages = [p for p in nav_pages() if p not in EXCLUDE]
    book_paths = {source_path(p) for p in pages}
    for page in pages:
        source, text = prepare(page, book_paths)
        target = out_dir / source
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")
        print(source)


if __name__ == "__main__":
    main()
