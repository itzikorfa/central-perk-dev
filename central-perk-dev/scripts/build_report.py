#!/usr/bin/env python3
"""Build the final report for a task: REPORT.md + REPORT.html.

Usage: build_report.py <task-id>      (run from the folder that holds work/)
       WORK_ROOT=/path/to/work build_report.py <task-id>

No AI model is used: it only stitches together what the Friends already wrote
(the "## Report" section at the end of each OUTPUT.md, plus COSTS.md),
so the report costs zero tokens. Standard library only.
"""
import html
import os
import re
import sys
from datetime import date

ORDER = [
    ("ross", "Ross", "Orchestrator"),
    ("phoebe", "Phoebe", "Requirements & edge cases"),
    ("gunther", "Gunther", "Tech scout"),
    ("rachel", "Rachel", "Design"),
    ("janice", "Janice", "Usage & flow"),
    ("joey", "Joey", "Code"),
    ("chandler", "Chandler", "Tests"),
    ("monica", "Monica", "Code & security review"),
]


def read(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return ""


def section(text, name):
    """Text under a '## <name>' or '### <name>' heading, up to the next ##/### heading or ---."""
    m = re.search(rf"^#{{2,3}}\s+{re.escape(name)}\s*$(.*?)(?=^#{{2,3}}\s|^---\s*$|\Z)", text, re.M | re.S)
    return m.group(1).strip() if m else ""


def filled(block):
    """True if the block has real content, not just the empty 'Did: / Why:' stub."""
    return any(l.strip() and not re.fullmatch(r"[-*]?\s*[\w ]+:\s*", l.strip()) for l in block.splitlines())


def spec_field(spec, label):
    m = re.search(rf"^{re.escape(label)}:\s*(.+)$", spec, re.M)
    return m.group(1).strip() if m else ""


def inline(s):
    s = html.escape(s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"\[([^\]]+)\]\((https?://[^)\s]+)\)", r'<a href="\2">\1</a>', s)
    return s


def md_to_html(md):
    out, in_list, table = [], False, []

    def flush_table():
        nonlocal table
        if not table:
            return
        rows = [r for r in table if not re.match(r"^\|\s*:?-{2,}", r)]
        cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
        out.append("<table>")
        for i, row in enumerate(cells):
            tag = "th" if i == 0 else "td"
            out.append("<tr>" + "".join(f"<{tag}>{inline(c)}</{tag}>" for c in row) + "</tr>")
        out.append("</table>")
        table = []

    for line in md.splitlines():
        if line.startswith("|"):
            if in_list:
                out.append("</ul>"); in_list = False
            table.append(line); continue
        flush_table()
        if re.match(r"^\s*[-*]\s+", line):
            if not in_list:
                out.append("<ul>"); in_list = True
            out.append("<li>" + inline(re.sub(r"^\s*[-*]\s+", "", line)) + "</li>")
            continue
        if in_list:
            out.append("</ul>"); in_list = False
        h = re.match(r"^(#{1,3})\s+(.*)", line)
        if h:
            n = len(h.group(1))
            out.append(f"<h{n}>{inline(h.group(2))}</h{n}>")
        elif line.strip():
            out.append(f"<p>{inline(line)}</p>")
    flush_table()
    if in_list:
        out.append("</ul>")
    return "\n".join(out)


CSS = """body{margin:0;background:#faf8f5;color:#1c1714;font:16px/1.6 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}
main{max-width:860px;margin:0 auto;padding:40px 24px 64px}
h1{font-size:30px;line-height:1.2;margin:0 0 8px}h2{font-size:21px;margin:36px 0 8px;padding-top:16px;border-top:1px solid #e6ded3}
h3{font-size:17px;margin:20px 0 4px}p,li{margin:4px 0}ul{padding-left:22px}
code{font:14px ui-monospace,SFMono-Regular,Menlo,monospace;background:#efe9e1;padding:1px 5px;border-radius:4px}
table{border-collapse:collapse;width:100%;margin:8px 0;font-size:15px;display:block;overflow-x:auto}
th,td{border:1px solid #e6ded3;padding:6px 10px;text-align:left;vertical-align:top}th{background:#f1ebe3}
a{color:#a24f12}.meta{color:#6b5a4c;font-size:15px}"""


def main():
    if len(sys.argv) != 2:
        sys.exit("Usage: build_report.py <task-id>")
    task = sys.argv[1]
    root = os.environ.get("WORK_ROOT", os.path.join(os.getcwd(), "work"))
    tdir = os.path.join(root, task)
    if not os.path.isdir(tdir):
        sys.exit(f"No task folder: {tdir}")

    spec = read(os.path.join(tdir, "SPEC.md"))
    title_m = re.search(r"^#\s+(.+)$", spec, re.M)
    title = title_m.group(1).strip() if title_m else task
    status = spec_field(spec, "Status") or "unknown"

    md = [f"# Final report — {title}", "",
          f"Task: `{task}` · Status: {status} · Built: {date.today().isoformat()}", "",
          "What each teammate did, why, and why it was the best approach. Full detail: `SPEC.md` and each teammate's `OUTPUT.md`.", ""]

    goal = section(spec, "Goal")
    if filled(goal) and "What and why" not in goal:
        md += ["## Goal", goal, ""]

    for key, name, role in ORDER:
        out_path = os.path.join(tdir, key, "OUTPUT.md")
        if not os.path.exists(out_path):
            continue
        rep = section(read(out_path), "Report")
        md += [f"## {name} — {role}", rep if filled(rep) else "- (no report written)", ""]

    costs = read(os.path.join(tdir, "COSTS.md"))
    rows = [l for l in costs.splitlines() if l.startswith("|")]
    if len(rows) > 2:
        md += ["## Cost per step", *rows, ""]

    open_q = section(spec, "Open questions / follow-ups")
    if filled(open_q):
        md += ["## Open questions", open_q, ""]

    md_text = "\n".join(md).rstrip() + "\n"
    with open(os.path.join(tdir, "REPORT.md"), "w", encoding="utf-8") as f:
        f.write(md_text)

    body = md_to_html(md_text).replace(
        f"<p>Task: <code>{html.escape(task)}</code>", f'<p class="meta">Task: <code>{html.escape(task)}</code>', 1)
    page = (f'<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n'
            f'<meta name="viewport" content="width=device-width, initial-scale=1">\n'
            f"<title>{html.escape(title)} — final report</title>\n<style>{CSS}</style>\n</head>\n"
            f"<body>\n<main>\n{body}\n</main>\n</body>\n</html>\n")
    with open(os.path.join(tdir, "REPORT.html"), "w", encoding="utf-8") as f:
        f.write(page)
    print(f"Wrote {tdir}/REPORT.md and REPORT.html")


if __name__ == "__main__":
    main()
