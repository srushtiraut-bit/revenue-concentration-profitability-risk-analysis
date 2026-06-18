"""
run_sql.py
Runs a .sql file against the AdventureWorks SQLite database and prints results.

Usage:
    python scripts/run_sql.py sql/01_sanity_check.sql
"""

import sqlite3
import sys
import os


DB_PATH = os.path.join("database", "adventureworks.db")


def strip_comments(sql_text):
    """Remove '-- comment' lines, keep everything else."""
    lines = []
    for line in sql_text.splitlines():
        if line.strip().startswith("--"):
            continue
        lines.append(line)
    return "\n".join(lines)


def run_sql_file(filepath):
    with open(filepath, "r") as f:
        script = f.read()

    script_no_comments = strip_comments(script)

    # Split into individual statements on semicolons
    statements = [s.strip() for s in script_no_comments.split(";") if s.strip()]

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    for i, statement in enumerate(statements, start=1):
        print(f"\n=== Query {i} ===")
        try:
            cur.execute(statement)
            rows = cur.fetchall()
            col_names = [desc[0] for desc in cur.description] if cur.description else []
            if col_names:
                print(col_names)
            for row in rows:
                print(row)
            if not rows:
                print("(no rows returned)")
        except sqlite3.Error as e:
            print(f"Error running statement: {e}")
            print(f"Statement was: {statement[:200]}")

    conn.close()


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python scripts/run_sql.py <path_to_sql_file>")
        sys.exit(1)

    run_sql_file(sys.argv[1])