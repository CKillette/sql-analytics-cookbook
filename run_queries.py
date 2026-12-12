"""Run one or all queries in ./queries against ecommerce.db and print results.

Usage:
    python data/generate_data.py          # build the database once
    python run_queries.py                 # run all queries
    python run_queries.py 05              # run a single query by number
"""
import sqlite3
import sys
from pathlib import Path

DB = Path("ecommerce.db")


def show(cur: sqlite3.Cursor) -> None:
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    widths = [max(len(str(c)), *(len(str(r[i])) for r in rows)) if rows else len(c)
              for i, c in enumerate(cols)]
    print("  ".join(c.ljust(w) for c, w in zip(cols, widths)))
    print("  ".join("-" * w for w in widths))
    for r in rows:
        print("  ".join(str(v).ljust(w) for v, w in zip(r, widths)))
    print(f"({len(rows)} rows)\n")


def main() -> None:
    if not DB.exists():
        sys.exit("ecommerce.db not found. Run: python data/generate_data.py")
    wanted = sys.argv[1] if len(sys.argv) > 1 else None
    con = sqlite3.connect(DB)
    for f in sorted(Path("queries").glob("*.sql")):
        if wanted and not f.name.startswith(wanted):
            continue
        print(f"=== {f.name} ===")
        show(con.execute(f.read_text()))


if __name__ == "__main__":
    main()
