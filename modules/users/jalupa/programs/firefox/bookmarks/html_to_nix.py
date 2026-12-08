#!/usr/bin/env python3
"""Convert a Firefox bookmarks HTML export into a home-manager bookmark list.

Usage: python3 html_to_nix.py <bookmarks.html> <out.nix>

The output matches the nested format of uni.nix: folders become directory
entries (name, toolbar, bookmarks = [...]), links become bookmark entries
(url plus optional name/keyword/tags). SHORTCUTURL maps to keyword, TAGS
(comma-separated) maps to the tags list. UNFILED_BOOKMARKS_FOLDER ("Other
Bookmarks") has no schema equivalent and is kept as a plain directory.
"""

import sys
from html.parser import HTMLParser

# Python's HTMLParser lowercases attribute names.
TOOLBAR_ATTR = "personal_toolbar_folder"
UNFILED_ATTR = "unfiled_bookmarks_folder"  # accepted but not representable


def q(value):
    """Escape a value for a Nix double-quoted indented string."""
    return (
        value.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", " ")
        .replace("\t", "    ")
    )


class BookmarkParser(HTMLParser):
    """Build the nested bookmark tree from a Netscape bookmark file."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.top = []       # top-level nodes (children of the root <DL>)
        self.frames = []    # stack of open folder nodes, innermost last
        self.heading = None  # pending folder info between </H3> and <DL>
        self.text = None     # list collecting text of the current <H3>/<A>

    def _target(self):
        return self.frames[-1]["bookmarks"] if self.frames else self.top

    def handle_starttag(self, tag, attrs):
        # HTMLParser lowercases tag names as well as attribute names.
        attrs = dict(attrs)
        if tag == "h3":
            self.heading = {
                "parts": [],
                "toolbar": TOOLBAR_ATTR in attrs,
            }
            self.text = self.heading["parts"]
        elif tag == "a":
            self.link = {
                "url": attrs.get("href", ""),
                "keyword": attrs.get("shortcuturl", ""),
                "tags": attrs.get("tags", ""),
                "parts": [],
            }
            self.text = self.link["parts"]
        elif tag == "dl":
            if self.heading is not None:
                # Every <H3> is followed by its <DL> in Firefox exports.
                folder = {
                    "name": "".join(self.heading["parts"]).strip(),
                    "toolbar": self.heading["toolbar"],
                    "bookmarks": [],
                }
                self.heading = None
                self._target().append(folder)
                self.frames.append(folder)
            # A <DL> without a preceding <H3> is the root list; nothing to do.

    def handle_endtag(self, tag):
        if tag == "a" and getattr(self, "link", None) is not None:
            link = self.link
            self.link = None
            name = "".join(link.pop("parts")).strip()
            node = {"url": link["url"]}
            if name:
                node["name"] = name
            if link["keyword"]:
                node["keyword"] = link["keyword"]
            if link["tags"]:
                node["tags"] = [t for t in link["tags"].split(",") if t]
            self._target().append(node)
        elif tag == "dl" and self.frames:
            self.frames.pop()

    def handle_data(self, data):
        if self.text is not None:
            self.text.append(data)


def parse_bookmarks(html):
    parser = BookmarkParser()
    parser.feed(html)
    parser.close()
    return parser.top


def render_node(node, level):
    """Render one node as Nix lines, indented for a list at `level`."""
    pad = "  " * level
    if node == "separator":
        return [pad + '"separator";']
    lines = [pad + "{"]
    if node.get("name"):
        lines.append(pad + '  name = "%s";' % q(node["name"]))
    if "bookmarks" in node:
        lines.append(pad + "  toolbar = %s;" % ("true" if node["toolbar"] else "false"))
        lines.append(pad + "  bookmarks = [")
        for child in node["bookmarks"]:
            lines.extend(render_node(child, level + 2))
        lines.append(pad + "  ];")
    else:
        if node.get("keyword"):
            lines.append(pad + '  keyword = "%s";' % q(node["keyword"]))
        lines.append(pad + '  url = "%s";' % q(node["url"]))
        if node.get("tags"):
            lines.append(pad + "  tags = [ %s ];" % " ".join('"%s"' % q(t) for t in node["tags"]))
    lines.append(pad + "}")
    return lines


def render_nix(roots):
    lines = ["["]
    for root in roots:
        lines.extend(render_node(root, 1))
    lines.append("]")
    return "\n".join(lines) + "\n"


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: html_to_nix.py <bookmarks.html> <out.nix>")
    with open(sys.argv[1], encoding="utf-8") as f:
        html = f.read()
    roots = parse_bookmarks(html)
    with open(sys.argv[2], "w", encoding="utf-8") as f:
        f.write(render_nix(roots))


if __name__ == "__main__":
    main()