#!/usr/bin/env python3
"""Package an Apollo JSON export for the iOS catalogue."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
from urllib.parse import urlsplit


ROOT = Path(__file__).resolve().parents[1] / "CambridgeTheses" / "Resources"
CHUNK_SIZE = 250


def encode(value):
    return (json.dumps(value, ensure_ascii=False, separators=(",", ":")) + "\n").encode()


def package(records, destination, version):
    if not isinstance(records, list) or not records or version < 1:
        raise ValueError("A non-empty array and a positive catalogue version are required.")
    ids, authors, supervisors, years = set(), set(), set(), []
    subjects = Counter()
    for record in records:
        if not isinstance(record, dict):
            raise ValueError("Every record must be an object.")
        identifier, title = record.get("_id"), record.get("title")
        if not isinstance(identifier, str) or not identifier.startswith("cambridge:") or identifier in ids:
            raise ValueError(f"Missing, invalid or duplicate Cambridge identifier: {identifier!r}")
        if not isinstance(title, str) or not title.strip():
            raise ValueError(f"Missing title for {identifier}")
        ids.add(identifier)
        for key, target in (("authors", authors), ("directors", supervisors)):
            values = record.get(key, [])
            if not isinstance(values, list) or not all(isinstance(value, str) for value in values):
                raise ValueError(f"Invalid {key} for {identifier}")
            target.update(values)
        topics = record.get("subjects_ucm", [])
        if not isinstance(topics, list) or not all(isinstance(topic, str) for topic in topics):
            raise ValueError(f"Invalid subjects for {identifier}")
        subjects.update(set(topics))
        date = record.get("defense_date") or record.get("pub_date") or ""
        if year := re.search(r"\b\d{4}\b", date):
            years.append(int(year.group()))
        for key in ("link", "pdf"):
            if url := record.get(key):
                parsed = urlsplit(url)
                if parsed.scheme != "https" or parsed.hostname not in {
                    "www.repository.cam.ac.uk", "api.repository.cam.ac.uk"
                }:
                    raise ValueError(f"Unexpected {key} URL for {identifier}")

    chunks = destination / "chunks"
    chunks.mkdir(parents=True, exist_ok=True)
    hashes = {}
    for offset in range(0, len(records), CHUNK_SIZE):
        name = f"chunk_{offset // CHUNK_SIZE:04}.json"
        data = encode(records[offset:offset + CHUNK_SIZE])
        hashes[name] = sha256(data).hexdigest()
        (chunks / name).write_bytes(data)
    for old in chunks.glob("chunk_*.json"):
        if old.name not in hashes:
            old.unlink()

    manifest = {
        "version": version, "total": len(ids), "authors": len(authors),
        "directors": len(supervisors), "subjects": len(subjects),
        "minDefense": min(years, default=None), "maxDefense": max(years, default=None),
        "chunkSize": CHUNK_SIZE, "chunks": len(hashes),
        "topSubjects": [{"name": topic, "count": n} for topic, n in
                        sorted(subjects.items(), key=lambda pair: (-pair[1], pair[0]))[:25]],
        "sourceRepository": "Apollo, University of Cambridge",
        "chunkSHA256": hashes,
    }
    (destination / "catalog.json").write_bytes(encode(manifest))
    print(f"Packaged {len(ids)} theses in {len(hashes)} chunks (version {version}).")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    parser.add_argument("--version", type=int, required=True)
    parser.add_argument("--destination", type=Path, default=ROOT)
    args = parser.parse_args()
    package(json.loads(args.export.read_text(encoding="utf-8")), args.destination, args.version)
