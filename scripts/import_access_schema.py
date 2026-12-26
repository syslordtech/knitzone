#!/usr/bin/env python3
"""
Simple script to transform the Access schema export (tables.csv, indexes.csv,
relations.csv, queries.csv) into PostgreSQL CREATE TABLE statements.

It is intended as a starter for the VB6→PostgreSQL migration.  The script
reads the CSV files produced by ExportAccessSchema.vba and writes a
schema‑seed SQL file that can be applied to the Postgres instance.

Usage
-----
    python scripts/import_access_schema.py \
        --tables tables.csv \
        --indexes indexes.csv \
        --relations relations.csv \
        --queries queries.csv \
        --output schema-generated.sql
"""

import argparse
import csv
import os
import sys


def read_csv(path: str) -> list[dict]:
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        return list(reader)


def main() -> None:
    parser = argparse.ArgumentParser(description="Convert Access schema CSVs to PostgreSQL SQL.")
    parser.add_argument("--tables", required=True, help="Path to tables.csv")
    parser.add_argument("--indexes", required=True, help="Path to indexes.csv")
    parser.add_argument("--relations", required=True, help="Path to relations.csv")
    parser.add_argument("--queries", required=True, help="Path to queries.csv")
    parser.add_argument("--output", required=True, help="Output SQL file path")
    args = parser.parse_args()

    # ---- tables -------------------------------------------------------
    tables_data = read_csv(args.tables)
    # Expected columns: TableName, FieldName, Type, Size, Ordinal, Required,
    # AllowZeroLength, DefaultValue
    tables: dict[str, dict] = {}
    for row in tables_data:
        tbl = row["TableName"]
        if tbl not in tables:
            tables[tbl] = {"columns": [], "primary": None, "unique": set()}
        col_info = {
            "name": row["FieldName"],
            "type": row["Type"],
            "size": row.get("Size", ""),
            "ordinal": int(row["Ordinal"]) if row["Ordinal"] else None,
            "required": row["Required"].strip().lower() == "yes",
            "allow_zero_length": row["AllowZeroLength"].strip().lower() == "yes",
            "default": row["DefaultValue"].strip() if row["DefaultValue"] else None,
        }
        tables[tbl]["columns"].append(col_info)
        if row.get("Primary", "").strip().lower() == "yes":
            tables[tbl]["primary"] = col_info["name"]

    # ---- indexes ------------------------------------------------------
    indexes_data = read_csv(args.indexes)
    # Expected columns: TableName, IndexName, Primary, Unique, Fields
    for row in indexes_data:
        tbl = row["TableName"]
        idx_name = row["IndexName"]
        is_primary = row["Primary"].strip().lower() == "yes"
        is_unique = row["Unique"].strip().lower() == "yes"
        fields = [f.strip() for f in row["Fields"].split("+") if f.strip()]
        # Store index info; we'll just emit a comment for now.
        if tbl in tables:
            tables[tbl]["indexes"] = tables[tbl].get("indexes", [])
            tables[tbl]["indexes"].append(
                {"name": idx_name, "primary": is_primary, "unique": is_unique, "fields": fields}
            )

    # ---- relations ----------------------------------------------------
    # Not used for CREATE TABLE but we record them for reference.
    relations_data = read_csv(args.relations)
    # Expected columns: RelationName, PrimaryTable, ForeignTable, Attributes

    # ---- queries ------------------------------------------------------
    queries_data = read_csv(args.queries)
    # Expected columns: QueryName, SQL

    # ---- generate SQL -------------------------------------------------
    sql_lines = []
    sql_lines.append("-- ============================================================")
    sql_lines.append("-- Auto‑generated from Access schema export")
    sql_lines.append("-- ============================================================")
    sql_lines.append("")

    for tbl_name, tbl_data in sorted(tables.items()):
        cols = tbl_data["columns"]
        # Determine column definitions
        definitions = []
        for c in cols:
            # Map simple Access types to PostgreSQL types;
            # this is a very naïve mapping and should be expanded for production.
            t = c["type"]
            if t in ("Text", "Long Text", "Memo"):
                pg_type = "TEXT"
            elif t in ("Number", "Integer", "Long Integer"):
                pg_type = "INTEGER"
            elif t in ("Currency"):
                pg_type = "NUMERIC(12,2)"
            elif t in ("Date/Time", "Date"):
                pg_type = "TIMESTAMP"
            elif t in ("Yes/No"):
                pg_type = "BOOLEAN"
            else:
                pg_type = "TEXT"  # fallback

            # Apply size if relevant
            if c["size"] and pg_type == "TEXT":
                pg_type = f"VARCHAR({c['size']})"
            elif c["size"] and pg_type.startswith("NUMERIC"):
                # size in Access is field size; for numeric we ignore or map
                pass

            # NOT NULL constraint
            not_null = "NOT NULL" if c["required"] else ""

            # DEFAULT
            default_str = ""
            if c["default"]:
                default_str = f"DEFAULT {c['default']}"

            col_def = f"{c['name']} {pg_type} {not_null} {default_str}".strip()
            # Remove extra spaces
            col_def = " ".join(col_def.split())
            definitions.append(col_def)

        # Primary key constraint
        pk_cols = [c["name"] for c in cols if c["name"] == tbl_data.get("primary")]
        pk_constraint = ""
        if pk_cols:
            pk_constraint = f", PRIMARY KEY ({', '.join(pk_cols)})"

        # Unique constraints from indexes
        unique_cons = []
        for idx in tbl_data.get("indexes", []):
            if idx["unique"] and not idx["primary"]:
                unique_cons.append(f"UNIQUE ({', '.join(idx['fields'])})")

        # Assemble CREATE TABLE
        body = ",\n".join(definitions)
        body += pk_constraint
        for uc in unique_cons:
            body += ",\n" + uc

        sql_lines.append(f"CREATE TABLE {tbl_name} (")
        sql_lines.append(body)
        sql_lines.append(");")
        sql_lines.append("")

    # ---- add comments for relations and indexes (optional) ------------
    sql_lines.append("-- Relations (exported from Access):")
    for row in relations_data:
        sql_lines.append(
            f"--   {row['RelationName']}: {row['PrimaryTable']} -> {row['ForeignTable']}"
        )
    sql_lines.append("")

    sql_lines.append("-- Indexes (exported from Access):")
    for row in indexes_data:
        sql_lines.append(
            f"--   {row['IndexName']} on {row['TableName']} ({row['Fields']})"
        )
    sql_lines.append("")

    # ---- queries ------------------------------------------------------
    sql_lines.append("-- Queries (exported from Access):")
    for row in queries_data:
        sql_lines.append(f"--   {row['QueryName']}: {row['SQL']}")
    sql_lines.append("")

    # Write output
    with open(args.output, "w", encoding="utf-8") as out:
        out.write("\n".join(sql_lines))

    print(f"Generated {args.output}")


if __name__ == "__main__":
    main()
