"""Verify the downloadable place and provenance manifest agree."""
import hashlib
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
manifest = json.loads((root / "release/manifest.json").read_text(encoding="utf-8-sig"))
artifact = (root / "release" / manifest["file"]).read_bytes()
assert artifact.startswith(b"<roblox!"), "Release must be a binary Roblox place"
assert len(artifact) == manifest["bytes"], "Release size changed"
assert hashlib.sha256(artifact).hexdigest() == manifest["sha256"], "Release hash mismatch"
assert len(manifest["sourceRevision"]) == 40, "Missing source revision"
print(f"PASS: final binary place and SHA-256 manifest ({len(artifact):,} bytes)")
