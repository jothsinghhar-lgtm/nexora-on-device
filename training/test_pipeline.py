from tokenizer import NexoraByteTokenizer
from dataset_pipeline import filter_and_deduplicate


def test_tokenizer_multilingual() -> None:
    tok = NexoraByteTokenizer()
    samples = [
        "Hello NEXORA!",
        "नमस्ते दुनिया",       # Hindi (Devanagari)
        "ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ",        # Punjabi (Gurmukhi)
        "こんにちは世界",        # Japanese (Kana + Kanji)
        "안녕하세요",            # Korean (Hangul)
        "مرحبا",               # Arabic
        "Привет",              # Russian (Cyrillic)
    ]
    for s in samples:
        ids = tok.encode(s, add_bos=True, add_eos=True)
        decoded = tok.decode(ids)
        assert decoded == s, f"Round-trip failed for {s!r}: got {decoded!r}"

    assert "Gurmukhi" in tok.detect_scripts("ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ")
    assert "Devanagari" in tok.detect_scripts("नमस्ते")
    assert "Hangul" in tok.detect_scripts("안녕하세요")
    print("[PASS] Multilingual tokenizer round-trip & script detection")


def test_dataset_pipeline() -> None:
    records = [
        {"text": "MIT sample", "license": "MIT"},
        {"text": "MIT sample", "license": "MIT"},  # duplicate
        {"text": "Unknown license", "license": "PROPRIETARY"},  # rejected
        {"text": "   ", "license": "CC0-1.0"},  # empty
        {"text": "Apache sample", "license": "Apache-2.0"},
    ]
    kept, stats = filter_and_deduplicate(records)
    assert len(kept) == 2
    assert stats["kept"] == 2
    assert stats["duplicate"] == 1
    assert stats["rejected_license"] == 1
    assert stats["empty"] == 1
    print(f"[PASS] Dataset pipeline filter & dedupe: {stats}")


if __name__ == "__main__":
    test_tokenizer_multilingual()
    test_dataset_pipeline()
