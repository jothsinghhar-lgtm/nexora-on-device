"""NEXORA Multilingual Byte-Level Tokenizer.

Supports Latin, Devanagari (Hindi), Gurmukhi (Punjabi), Kanji/Kana (Japanese),
Han (Chinese), Hangul (Korean), Arabic, and Cyrillic (Russian) losslessly via UTF-8.
"""

from __future__ import annotations

import json
import unicodedata
from pathlib import Path
from typing import Dict, List


SPECIAL_TOKENS = ["<pad>", "<bos>", "<eos>", "<unk>", "<|user|>", "<|assistant|>", "<|system|>"]


class NexoraByteTokenizer:
    def __init__(self) -> None:
        self.special_to_id: Dict[str, int] = {tok: i for i, tok in enumerate(SPECIAL_TOKENS)}
        self.id_to_special: Dict[int, str] = {i: tok for tok, i in self.special_to_id.items()}
        self.byte_offset = len(SPECIAL_TOKENS)
        self.vocab_size = self.byte_offset + 256

    def detect_scripts(self, text: str) -> List[str]:
        scripts = set()
        for ch in text:
            if ch.isspace():
                continue
            name = unicodedata.name(ch, "")
            if "GURMUKHI" in name:
                scripts.add("Gurmukhi")
            elif "DEVANAGARI" in name:
                scripts.add("Devanagari")
            elif "HIRAGANA" in name or "KATAKANA" in name:
                scripts.add("Kana")
            elif "CJK" in name:
                scripts.add("CJK/Kanji")
            elif "HANGUL" in name:
                scripts.add("Hangul")
            elif "ARABIC" in name:
                scripts.add("Arabic")
            elif "CYRILLIC" in name:
                scripts.add("Cyrillic")
            elif "LATIN" in name:
                scripts.add("Latin")
        return sorted(scripts)

    def encode(self, text: str, add_bos: bool = True, add_eos: bool = False) -> List[int]:
        ids: List[int] = []
        if add_bos:
            ids.append(self.special_to_id["<bos>"])
        for b in text.encode("utf-8"):
            ids.append(self.byte_offset + b)
        if add_eos:
            ids.append(self.special_to_id["<eos>"])
        return ids

    def decode(self, ids: List[int]) -> str:
        buf = bytearray()
        for token_id in ids:
            if token_id in self.id_to_special:
                continue
            byte_val = token_id - self.byte_offset
            if 0 <= byte_val <= 255:
                buf.append(byte_val)
        return buf.decode("utf-8", errors="replace")

    def save(self, path: str | Path) -> None:
        Path(path).write_text(
            json.dumps(
                {
                    "type": "nexora_byte_utf8_v1",
                    "vocab_size": self.vocab_size,
                    "special_tokens": SPECIAL_TOKENS,
                },
                indent=2,
            ),
            encoding="utf-8",
        )
