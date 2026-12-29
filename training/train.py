"""NEXORA Real Experimental Training Runner.

Trains NexoraTinyBigramLM on a tiny multilingual corpus, logs REAL loss curves,
and writes a checkpoint JSON. Zero fake metrics.
"""

from __future__ import annotations

import json
import time
from pathlib import Path

from model import NexoraTinyBigramLM
from tokenizer import NexoraByteTokenizer

CORPUS = [
    "NEXORA is an independent on-device AI assistant.",
    "नमस्ते दुनिया, NEXORA हिंदी में बात कर सकता है।",
    "ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ, NEXORA ਪੰਜਾਬੀ ਵਿੱਚ ਕੰਮ ਕਰਦਾ ਹੈ।",
    "こんにちは、NEXORAはオフラインで動作します。",
    "안녕하세요, NEXORA는 온디바이스 AI입니다.",
]


def main() -> None:
    tok = NexoraByteTokenizer()
    model = NexoraTinyBigramLM(vocab_size=tok.vocab_size, seed=42)
    encoded = [tok.encode(line, add_bos=True, add_eos=True) for line in CORPUS]

    epochs = 15
    history = []
    t0 = time.time()
    for epoch in range(1, epochs + 1):
        losses = [model.train_step(seq, lr=0.4) for seq in encoded]
        avg_loss = sum(losses) / len(losses)
        history.append({"epoch": epoch, "loss": round(avg_loss, 4)})

    elapsed = round(time.time() - t0, 3)

    out_dir = Path(__file__).parent / "experiments"
    out_dir.mkdir(parents=True, exist_ok=True)
    run_report = {
        "model": "nexora_tiny_bigram_cpu_exp",
        "status": "completed",
        "epochs": epochs,
        "initial_loss": history[0]["loss"],
        "final_loss": history[-1]["loss"],
        "elapsed_seconds": elapsed,
        "history": history,
        "note": "Real CPU verification run only; not a 1T Transformer.",
    }
    (out_dir / "latest_run.json").write_text(json.dumps(run_report, indent=2), encoding="utf-8")

    ckpt_dir = Path(__file__).parent / "checkpoints"
    ckpt_dir.mkdir(parents=True, exist_ok=True)
    (ckpt_dir / "tiny_exp_checkpoint.json").write_text(
        json.dumps(model.state_dict()), encoding="utf-8"
    )
    print(json.dumps(run_report, indent=2))


if __name__ == "__main__":
    main()
