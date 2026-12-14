#!/usr/bin/env python3
"""Verify the bundled catalogue and each expected chunk."""

from hashlib import sha256
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
manifest = json.loads((root / "catalog.json").read_bytes())
ids = set()
for index in range(manifest["chunks"]):
    name = f"chunk_{index:04}.json"
    data = (root / "chunks" / name).read_bytes()
    if sha256(data).hexdigest() != manifest["chunkSHA256"][name]:
        sys.exit(f"Invalid checksum: {name}")
    for record in json.loads(data):
        identifier = record["_id"]
        if not identifier.startswith("cambridge:") or identifier in ids or not record["title"]:
            sys.exit(f"Invalid or duplicate record: {identifier}")
        ids.add(identifier)
if len(ids) != manifest["total"]:
    sys.exit(f"Expected {manifest['total']} theses, found {len(ids)}.")
print(f"Verified {len(ids)} Cambridge thesis records.")
