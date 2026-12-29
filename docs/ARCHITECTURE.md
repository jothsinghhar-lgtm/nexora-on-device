# PROJECT NEXORA — Complete Architecture Blueprint

> **Vision**: An independent, multilingual, multimodal AI assistant and on-device foundation-model ecosystem for Android with a long-term sparse Mixture-of-Experts (MoE) target of **1 Trillion total parameters** (built progressively from feasible experimental models — never faked by config inflation).

## 1. Environment & Repository Audit

- **Target repository**: `/home/antigravity/Nexora-ai` (public, initialized empty).
- **Note on private repo**: `jothsinghhar-lgtm/nexora` returned HTTP 403 (`Write access to repository not granted`) from this VM integration, so this reconstruction is built cleanly inside `Nexora-ai` with zero destructive changes to any existing repo.
- **Host hardware**: 4 CPU cores, 15 GiB RAM, 85 GB free disk (suitable for unit tests, Flutter analysis/build, tokenizer & small experimental model training, NOT for training a 1T model locally).
- **Toolchain**: Flutter (`/opt/flutter/bin/flutter`), Java, Gradle, Python 3, Node.js, CMake, G++, Rust/Cargo.

## 2. Monorepo Structure

```text
Nexora-ai/
├── docs/
│   ├── ARCHITECTURE.md           # This blueprint
│   └── ENGINEERING_LOG.md        # Live log of completed work, tests & limitations
├── android_app/                  # Flutter Android app (Fire Theme UI + On-Device Engine)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── theme/
│   │   │   └── fire_theme.dart   # Deep black, molten orange, glowing red, amber highlights
│   │   ├── models/
│   │   │   └── model_catalog.dart# Real model profiles (Mini, Standard, Advanced, Reasoning, Coding)
│   │   ├── core/
│   │   │   ├── hardware_guard.dart       # RAM, storage, ABI & compatibility checks
│   │   │   ├── download_manager.dart     # Resumable HTTP downloads + SHA-256 verification
│   │   │   ├── inference_engine.dart     # On-device runtime interface (llama.cpp / GGUF)
│   │   │   ├── memory_store.dart         # Local conversation history & long-term memory
│   │   │   ├── agent_orchestrator.dart   # Permission-controlled tool/task planning
│   │   │   └── multimodal_service.dart   # Image, voice, audio & document pipeline hooks
│   │   ├── screens/
│   │   │   ├── home_screen.dart
│   │   │   ├── chat_screen.dart
│   │   │   ├── marketplace_screen.dart
│   │   │   ├── agents_screen.dart
│   │   │   ├── memory_screen.dart
│   │   │   ├── knowledge_screen.dart
│   │   │   ├── training_lab_screen.dart
│   │   │   ├── dev_studio_screen.dart
│   │   │   ├── settings_screen.dart
│   │   │   └── admin_screen.dart
│   │   └── widgets/
│   │       └── nexora_shell.dart # Responsive 10-destination navigation shell
│   └── test/
│       └── nexora_core_test.dart # Unit tests for hardware guard, catalog & memory
├── native_engine/                # C++ llama.cpp / GGUF bridge (CMake)
│   ├── CMakeLists.txt
│   └── nexora_llama_bridge.cpp   # Native JNI/FFI contract for model load/generate/unload
├── training/                     # Foundation-model training & evaluation pipeline (Python)
│   ├── README.md
│   ├── configs/
│   │   ├── nexora_tiny_exp.json  # Feasible experimental model config (local CPU/GPU)
│   │   └── nexora_1t_moe_blueprint.json # Architectural spec for future 1T sparse MoE
│   ├── model.py                  # PyTorch-style / pure-NumPy Transformer + MoE reference
│   ├── tokenizer.py              # Multilingual byte-level BPE tokenizer (Latin, Devanagari, Gurmukhi, Kanji/Kana, Hangul, Arabic, Cyrillic)
│   ├── dataset_pipeline.py       # License-checked, deduplicated JSONL ingestion pipeline
│   ├── train.py                  # Real experimental training loop with checkpoints & loss log
│   └── evaluate.py               # Reproducible benchmark harness (math, logic, code, multilingual)
└── supabase/
    └── schema.sql                # Secure Postgres schema with RLS policies
```

## 3. Core Subsystems

| Subsystem | Responsibility | Offline Capable? |
|---|---|---|
| **NEXORA CORE** | Model runtime, GGUF loader, tokenizer, KV cache context manager, streaming output | Yes |
| **NEXORA BRAIN** | Language, reasoning, math, coding, science, instruction following (backed by loaded model weights) | Yes |
| **NEXORA MEMORY** | Conversation history, long-term memory, retrieval, preferences, user controls | Yes |
| **NEXORA AGENT** | Task planning, permission-controlled tool execution, file/code workflows | Yes (local tools) |
| **NEXORA MULTIMODAL** | Image, voice (STT/TTS), audio, document understanding hooks | Local + optional plugin |

## 4. Product Tier Model Profiles

Each profile maps to a **real, legally licensed downloadable GGUF artifact** (and clearly labels whether weights are imported open-source base weights or independently trained NEXORA checkpoints — never misrepresenting imported weights as independently pretrained):

1. **NEXORA Mini** — Compact 1B–1.5B Q4_K_M (~0.9 GB download, ~2.0 GB RAM)
2. **NEXORA Standard** — Balanced 3B Q4_K_M (~2.0 GB download, ~3.8 GB RAM)
3. **NEXORA Advanced** — High-capability 7B–8B Q4_K_M (~4.9 GB download, ~6.8 GB RAM)
4. **NEXORA Reasoning** — CoT / reasoning-tuned 7B–8B Q4_K_M (~4.9 GB download, ~7.0 GB RAM)
5. **NEXORA Coding** — Code-specialized 7B Q4_K_M (~4.4 GB download, ~6.5 GB RAM)

## 5. Hardware Protection Rules

- Never assume free storage implies sufficient RAM.
- Enforce `availableRamMB >= model.requiredRamMB` before loading.
- Enforce `availableStorageMB >= model.downloadSizeMB * 1.25` before downloading (headroom for partial file + verification).
- Check Android ABI (`arm64-v8a` recommended) and warn clearly on slow CPU-only inference.
- Safely unload any active model and release native handles before loading a new model or deleting files.

## 6. Cloud Independence Guarantee

- Normal conversations route **exclusively** to the loaded on-device model.
- OpenRouter or other third-party cloud APIs are **never** used silently and remain disabled unless explicitly enabled by the user as a manual fallback.
