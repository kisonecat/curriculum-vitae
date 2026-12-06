#!/usr/bin/env python3
# make_talks_docx.py — builds a DOCX of talks as bulleted lists; parses ranges & month-only dates
import sys
import importlib.util
from pathlib import Path
from datetime import datetime
from typing import List, Dict, Any, Optional
import re

# ----------------------- Dependencies -----------------------
try:
    import docx
    from docx.shared import Pt
    from docx.oxml import OxmlElement
    from docx.oxml.ns import qn
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.enum.style import WD_STYLE_TYPE
    from docx.opc.constants import RELATIONSHIP_TYPE
except ImportError as e:
    raise SystemExit("Missing dependency: python-docx\nInstall with: pip install python-docx") from e

# ----------------------- Collection -------------------------
_COLLECTED: List[Dict[str, Any]] = []

# Month normalization (supports common abbrevs and misspellings)
_MONTHS_FULL = {
    1: "January",  2: "February", 3: "March",     4: "April",
    5: "May",      6: "June",     7: "July",      8: "August",
    9: "September",10: "October", 11: "November", 12: "December"
}
_MONTH_LOOKUP = {
    "january":1, "jan":1,
    "february":2, "feb":2, "febuary":2,  # typo
    "march":3, "mar":3,
    "april":4, "apr":4,
    "may":5,
    "june":6, "jun":6,
    "july":7, "jul":7,
    "august":8, "aug":8,
    "september":9, "sep":9, "sept":9,
    "october":10, "oct":10, "oct.":10,
    "november":11, "nov":11,
    "december":12, "dec":12,
}

_RANGE_RE = re.compile(
    r"""^\s*
        (?P<mon>[A-Za-z\.]+)\s+
        (?P<d1>\d{1,2})\s*
        (?:[-–—]{1,2}|\s+to\s+)\s*
        (?P<d2>\d{1,2})
        \s*,?\s*
        (?P<year>\d{4})
        \s*$""",
    re.VERBOSE
)

_SINGLE_RE = re.compile(
    r"""^\s*
        (?P<mon>[A-Za-z\.]+)\s+
        (?P<d1>\d{1,2})
        \s*,?\s*
        (?P<year>\d{4})
        \s*$""",
    re.VERBOSE
)

_MONTH_ONLY_RE = re.compile(
    r"""^\s*
        (?P<mon>[A-Za-z\.]+)
        \s*,?\s*
        (?P<year>\d{4})
        \s*$""",
    re.VERBOSE
)

def _mon_to_num(mon_raw: str) -> Optional[int]:
    m = mon_raw.strip().lower().rstrip(".")
    return _MONTH_LOOKUP.get(m)

def _display_month(mon_num: int) -> str:
    return _MONTHS_FULL.get(mon_num, "")

def _parse_date_info(date_str: str) -> Dict[str, Any]:
    """
    Returns dict with:
      - date: datetime for sorting/grouping (start day or 1st of month)
      - display_date: normalized pretty string (keeps ranges/month-only)
      - ok: bool indicating whether parsed
    Handles:
      * 'July 13--16, 2020', 'October 8--9 2015', 'Jan 10–12, 2018'
      * 'February 7, 2017' (also 'Febuary')
      * 'March 2015' (month-only)
    """
    s = (date_str or "").strip()
    if not s:
        return {"date": None, "display_date": "", "ok": False}

    # Normalize hyphen variants to an en dash for display construction
    s_clean = re.sub(r"[-–—]{2,}", "–", s)  # collapse multiple dashes
    s_clean = re.sub(r"\s*[-–—]\s*", "–", s_clean)  # trim spaces around dash

    # Try range first
    m = _RANGE_RE.match(s_clean)
    if m:
        mon_num = _mon_to_num(m.group("mon"))
        if mon_num:
            d1 = int(m.group("d1"))
            d2 = int(m.group("d2"))
            year = int(m.group("year"))
            # Sorting/grouping date = start of range
            date_obj = datetime(year, mon_num, d1)
            display = f"{_display_month(mon_num)} {d1}–{d2}, {year}"
            return {"date": date_obj, "display_date": display, "ok": True}

    # Try single day
    m = _SINGLE_RE.match(s_clean)
    if m:
        mon_num = _mon_to_num(m.group("mon"))
        if mon_num:
            d1 = int(m.group("d1"))
            year = int(m.group("year"))
            date_obj = datetime(year, mon_num, d1)
            display = f"{_display_month(mon_num)} {d1}, {year}"
            return {"date": date_obj, "display_date": display, "ok": True}

    # Try month-only
    m = _MONTH_ONLY_RE.match(s_clean)
    if m:
        mon_num = _mon_to_num(m.group("mon"))
        if mon_num:
            year = int(m.group("year"))
            date_obj = datetime(year, mon_num, 1)
            display = f"{_display_month(mon_num)} {year}"
            return {"date": date_obj, "display_date": display, "ok": True}

    # Last resort: very forgiving manual nudges
    # Insert comma before year if missing after digits
    s_nudge = re.sub(r"(\d{1,2})\s+(\d{4})$", r"\1, \2", s_clean)
    # Replace double hyphen with single en dash
    s_nudge = s_nudge.replace("--", "–")
    # Try again with patterns
    for pat in (_RANGE_RE, _SINGLE_RE, _MONTH_ONLY_RE):
        m = pat.match(s_nudge)
        if m:
            mon_num = _mon_to_num(m.group("mon"))
            if not mon_num:
                break
            year = int(m.group("year"))
            if pat is _RANGE_RE:
                d1 = int(m.group("d1")); d2 = int(m.group("d2"))
                return {
                    "date": datetime(year, mon_num, d1),
                    "display_date": f"{_display_month(mon_num)} {d1}–{d2}, {year}",
                    "ok": True,
                }
            elif pat is _SINGLE_RE:
                d1 = int(m.group("d1"))
                return {
                    "date": datetime(year, mon_num, d1),
                    "display_date": f"{_display_month(mon_num)} {d1}, {year}",
                    "ok": True,
                }
            else:
                return {
                    "date": datetime(year, mon_num, 1),
                    "display_date": f"{_display_month(mon_num)} {year}",
                    "ok": True,
                }

    # Give up (rare); keep original
    return {"date": None, "display_date": s, "ok": False}

def local_talk(title: str, venue: str, date_str: str):
    """Usage in talks.py: local_talk('Title','Venue','Month D, YYYY' or 'Month D--D, YYYY' or 'Month YYYY')"""
    info = _parse_date_info(date_str)
    _COLLECTED.append({
        "kind": "Local",
        "title": title or "",
        "venue": venue or "",
        "session": "",
        "location": "",
        "url": "",
        "date_str": date_str or "",
        "display_date": info["display_date"],
        "date": info["date"],
    })

def conference_talk(title: str, session: str, url: str, location: str, date_str: str):
    """Usage in talks.py: conference_talk('Title','Session','URL','Location','Month D, YYYY'|'Month D--D, YYYY'|'Month YYYY')"""
    info = _parse_date_info(date_str)
    _COLLECTED.append({
        "kind": "Conference",
        "title": title or "",
        "venue": "",
        "session": session or "",
        "location": location or "",
        "url": (url or "").strip(),
        "date_str": date_str or "",
        "display_date": info["display_date"],
        "date": info["date"],
    })

# ----------------------- DOCX helpers -----------------------
def _ensure_styles(document: docx.Document):
    styles = document.styles
    normal = styles["Normal"]
    normal.font.name = "Calibri"
    normal.font.size = Pt(11)
    if "Small Caption" not in styles:
        sc = styles.add_style("Small Caption", WD_STYLE_TYPE.PARAGRAPH)
        sc.base_style = styles["Caption"] if "Caption" in styles else styles["Normal"]
        sc.font.size = Pt(9)

def _add_header_footer(document: docx.Document, title_text: str):
    section = document.sections[0]
    header = section.header
    hp = header.paragraphs[0] if header.paragraphs else header.add_paragraph()
    hp.text = title_text
    hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    footer = section.footer
    fp = footer.paragraphs[0] if footer.paragraphs else footer.add_paragraph()
    fp.style = document.styles["Small Caption"]
    fp.text = f"Generated on {datetime.now().strftime('%Y-%m-%d %H:%M')}"

def _add_hyperlink(paragraph, url: str, text: str):
    """Insert a clickable hyperlink into `paragraph`."""
    if not url:
        run = paragraph.add_run(text); run.bold = True; return run
    part = paragraph.part
    r_id = part.relate_to(url, RELATIONSHIP_TYPE.HYPERLINK, is_external=True)
    hyperlink = OxmlElement('w:hyperlink'); hyperlink.set(qn('r:id'), r_id)
    new_run = OxmlElement('w:r'); rPr = OxmlElement('w:rPr')
    u = OxmlElement('w:u'); u.set(qn('w:val'), 'single'); rPr.append(u)
    color = OxmlElement('w:color'); color.set(qn('w:val'), '0000FF'); rPr.append(color)
    new_run.append(rPr)
    t = OxmlElement('w:t'); t.text = text; new_run.append(t)
    hyperlink.append(new_run)
    paragraph._p.append(hyperlink)
    return hyperlink

def _pretty_date(it: Dict[str, Any]) -> str:
    # Prefer parsed display_date (keeps ranges or month-only)
    if it.get("display_date"):
        return it["display_date"]
    d = it.get("date")
    if d:
        return f"{_display_month(d.month)} {d.day}, {d.year}"
    return it.get("date_str") or ""

def _write_year_section(document: docx.Document, year: str, items: List[Dict[str, Any]]):
    document.add_heading(year, level=1)
    for it in items:
        p = document.add_paragraph()
        try:
            p.style = document.styles["List Bullet"]
        except KeyError:
            pass
        date_txt = _pretty_date(it)
        parts_exist = any([date_txt, it.get("title"), it.get("session") or it.get("venue"), it.get("location")])

        if date_txt:
            p.add_run(date_txt)
            p.add_run(" — ")

        title = it.get("title") or ""
        url = (it.get("url") or "").strip()
        if title:
            if url:
                _add_hyperlink(p, url, title)
            else:
                tr = p.add_run(title); tr.bold = True

        vs = it.get("venue") or it.get("session") or ""
        if vs:
            if title:
                p.add_run(", ")
            vr = p.add_run(vs); vr.italic = True

        loc = it.get("location") or ""
        if loc:
            p.add_run(f" ({loc})")

        if parts_exist:
            p.add_run(".")

def _write_docx(items: List[Dict[str, Any]], out_path: Path):
    document = docx.Document()
    _ensure_styles(document)
    _add_header_footer(document, "Talks & Seminars")
    document.add_heading("Invited Talks & Seminars", level=0)

    # Sort dated first (desc), then anything still unparsable
    def key(it):
        d = it.get("date")
        return (d is None, 0 if d is None else -int(d.timestamp()))
    items_sorted = sorted(items, key=key)

    # Group by year (use parsed 'date'); keep truly unparsable under 'Undated'
    by_year: Dict[str, List[Dict[str, Any]]] = {}
    undated_bucket: List[Dict[str, Any]] = []
    for it in items_sorted:
        if it.get("date"):
            year = str(it["date"].year)
            by_year.setdefault(year, []).append(it)
        else:
            undated_bucket.append(it)

    year_keys = sorted(by_year.keys(), key=int, reverse=True)
    for y in year_keys:
        _write_year_section(document, y, by_year[y])
    if undated_bucket:
        _write_year_section(document, "Undated", undated_bucket)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    document.save(str(out_path))

# ----------------------- Import runner ----------------------
def _exec_talks_file(talks_path: Path):
    """Execute the user's talks.py so its calls hit our collectors."""
    spec = importlib.util.spec_from_file_location("user_talks", str(talks_path))
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Cannot import from {talks_path}")
    module = importlib.util.module_from_spec(spec)
    module.local_talk = local_talk               # type: ignore[attr-defined]
    module.conference_talk = conference_talk     # type: ignore[attr-defined]
    sys.modules["user_talks"] = module
    spec.loader.exec_module(module)

# ----------------------- CLI -------------------------------
def main():
    if len(sys.argv) < 2:
        print("Usage: python make_talks_docx.py /path/to/talks.py [output.docx]")
        sys.exit(2)
    talks_path = Path(sys.argv[1]).resolve()
    if not talks_path.exists():
        raise SystemExit(f"Could not find talks file: {talks_path}")
    out_path = Path(sys.argv[2]).resolve() if len(sys.argv) >= 3 else talks_path.with_name("talks_formatted.docx")

    _COLLECTED.clear()
    _exec_talks_file(talks_path)

    if not _COLLECTED:
        raise SystemExit("No talks collected. Make sure your talks.py calls local_talk(...) or conference_talk(...).")

    _write_docx(_COLLECTED, out_path)
    print(f"Wrote: {out_path}")

if __name__ == "__main__":
    main()

