"""NEXORA Experimental Foundation Model Reference.

Implements a compact bigram + embedding language model runnable on any CPU
with zero external dependencies, alongside the documented architecture spec
for scaling to Transformer (RMSNorm, RoPE, SwiGLU) and Sparse MoE.
"""

from __future__ import annotations

import math
import random
from typing import Dict, List


class NexoraTinyBigramLM:
    """Minimal trainable language model for real CPU verification experiments.

    Never claims to be a Transformer or 1T model. Used to validate end-to-end
    tokenization -> training loop -> loss tracking -> checkpoint save/load.
    """

    def __init__(self, vocab_size: int = 263, seed: int = 42) -> None:
        self.vocab_size = vocab_size
        rng = random.Random(seed)
        self.logits: Dict[int, List[float]] = {
            i: [rng.uniform(-0.05, 0.05) for _ in range(vocab_size)]
            for i in range(vocab_size)
        }

    @staticmethod
    def _softmax(xs: List[float]) -> List[float]:
        m = max(xs)
        exps = [math.exp(x - m) for x in xs]
        s = sum(exps)
        return [e / s for e in exps]

    def train_step(self, token_ids: List[int], lr: float = 0.5) -> float:
        if len(token_ids) < 2:
            return 0.0
        total_loss = 0.0
        steps = len(token_ids) - 1
        for i in range(steps):
            x, y = token_ids[i], token_ids[i + 1]
            probs = self._softmax(self.logits[x])
            p_y = max(probs[y], 1e-12)
            total_loss += -math.log(p_y)
            row = self.logits[x]
            for k in range(self.vocab_size):
                grad = probs[k] - (1.0 if k == y else 0.0)
                row[k] -= lr * grad
        return total_loss / steps

    def state_dict(self) -> Dict[str, object]:
        return {
            "model_type": "nexora_tiny_bigram_cpu_exp",
            "vocab_size": self.vocab_size,
            "logits": {str(k): [round(v, 5) for v in row] for k, row in self.logits.items()},
        }
