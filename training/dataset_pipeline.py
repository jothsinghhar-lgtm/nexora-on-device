"""NEXORA License-Checked & Deduplicated Dataset Ingestion Pipeline."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Iterable, List, Dict, Set

ALLOWED_LICENSES = {
    "MIT",
    "Apache-2.0",
    "BSD-3-Clause",
    "CC-BY-4.0",
    "CC-BY-SA-4.0",
    "CC0-1.0",
    "Public Domain",
}


def sha256_text(text: str) -> str:
    return hashlib.sha256(text.strip().encode("utf-8")).hexdigest()


def filter_and_deduplicate(records: Iterable[Dict]) -> tuple[List[Dict], Dict[str, int]]:
    seen: Set[str] = set()
    kept: List[Dict] = []
    stats = {"total": 0, "kept": 0, "rejected_license": 0, "duplicate": 0, "empty": 0}

    for rec in records:
        stats["total"] += 1
        text = str(rec.get("text", "")).strip()
        lic = str(rec.get("license", "")).strip()
        if not text:
            stats["empty"] += 1
            continue
        if lic not in ALLOWED_LICENSES:
            stats["rejected_license"] += 1
            continue
        digest = sha256_text(text)
        if digest in seen:
            stats["duplicate"] += 1
            continue
        seen.add(digest)
        rec_out = dict(rec)
        rec_out["sha256"] = digest
        kept.append(rec_out)
        stats["kept"] += 1

    return kept, stats


def write_jsonl(records: Iterable[Dict], output_path: str | Path) -> None:
    p = Path(output_path)
    p.parent.mkdir(parents=True, exist_ok=True)
    with p.open("w", encoding="utf-8") as f:
        for r in records:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
