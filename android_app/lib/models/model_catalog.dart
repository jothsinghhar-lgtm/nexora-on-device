enum WeightOrigin {
  importedBaseWeight,
  nexoraPretrained,
}

class NexoraModelProfile {
  final String id;
  final String tierName;
  final String artifactName;
  final WeightOrigin weightOrigin;
  final String license;
  final String parameterCount;
  final String quantization;
  final int downloadSizeMB;
  final int requiredRamMB;
  final int contextLength;
  final String sha256;
  final String downloadUrl;
  final List<String> languages;
  final List<String> capabilities;
  final String version;

  const NexoraModelProfile({
    required this.id,
    required this.tierName,
    required this.artifactName,
    required this.weightOrigin,
    required this.license,
    required this.parameterCount,
    required this.quantization,
    required this.downloadSizeMB,
    required this.requiredRamMB,
    required this.contextLength,
    required this.sha256,
    required this.downloadUrl,
    required this.languages,
    required this.capabilities,
    required this.version,
  });

  String get originLabel => weightOrigin == WeightOrigin.nexoraPretrained
      ? 'NEXORA Pretrained'
      : 'Imported Licensed Base Weight';
}

/// Product tier catalog mapped to real downloadable GGUF artifact specs.
/// Never misrepresents imported open-source weights as independently pretrained.
const List<NexoraModelProfile> kNexoraModelCatalog = [
  NexoraModelProfile(
    id: 'nexora-tiny-internal',
    tierName: 'NEXORA Tiny (Bundled)',
    artifactName: 'nexora_tiny_exp.json',
    weightOrigin: WeightOrigin.nexoraPretrained,
    license: 'NEXORA-Internal',
    parameterCount: '~69K (CPU exp)',
    quantization: 'FP32-JSON',
    downloadSizeMB: 1,
    requiredRamMB: 128,
    contextLength: 256,
    sha256: 'BUNDLED_IN_APP_ASSETS',
    downloadUrl: 'asset://assets/models/nexora_tiny_exp.json',
    languages: ['en', 'hi', 'pa', 'ja', 'ko'],
    capabilities: ['bundled_offline', 'tokenizer_test', 'internal_checkpoint'],
    version: '0.1.0',
  ),
  NexoraModelProfile(
    id: 'nexora-nano-0.5b',
    tierName: 'NEXORA Nano',
    artifactName: 'Qwen2.5-0.5B-Instruct-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'Apache-2.0',
    parameterCount: '0.5B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 398,
    requiredRamMB: 1024,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf',
    languages: ['en', 'hi', 'pa', 'ja', 'zh', 'ko', 'de', 'fr', 'es', 'ar', 'ru', 'pt'],
    capabilities: ['chat', 'ultra_compact', 'fast_offline'],
    version: '1.0.0',
  ),
  NexoraModelProfile(
    id: 'nexora-mini-1.5b',
    tierName: 'NEXORA Mini',
    artifactName: 'Qwen2.5-1.5B-Instruct-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'Apache-2.0',
    parameterCount: '1.5B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 986,
    requiredRamMB: 2048,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf',
    languages: ['en', 'hi', 'pa', 'ja', 'zh', 'ko', 'de', 'fr', 'es', 'ar', 'ru', 'pt'],
    capabilities: ['chat', 'fast_offline', 'translation', 'summarization'],
    version: '1.0.0',
  ),
  NexoraModelProfile(
    id: 'nexora-standard-3b',
    tierName: 'NEXORA Standard',
    artifactName: 'Qwen2.5-3B-Instruct-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'Apache-2.0',
    parameterCount: '3.0B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 2050,
    requiredRamMB: 3800,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf',
    languages: ['en', 'hi', 'pa', 'ja', 'zh', 'ko', 'de', 'fr', 'es', 'ar', 'ru', 'pt'],
    capabilities: ['chat', 'reasoning', 'coding', 'multilingual'],
    version: '1.0.0',
  ),
  NexoraModelProfile(
    id: 'nexora-advanced-7b',
    tierName: 'NEXORA Advanced',
    artifactName: 'Qwen2.5-7B-Instruct-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'Apache-2.0',
    parameterCount: '7.6B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 4680,
    requiredRamMB: 6800,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/Qwen/Qwen2.5-7B-Instruct-GGUF/resolve/main/qwen2.5-7b-instruct-q4_k_m.gguf',
    languages: ['en', 'hi', 'pa', 'ja', 'zh', 'ko', 'de', 'fr', 'es', 'ar', 'ru', 'pt'],
    capabilities: ['chat', 'deep_reasoning', 'long_context', 'multilingual'],
    version: '1.0.0',
  ),
  NexoraModelProfile(
    id: 'nexora-reasoning-7b',
    tierName: 'NEXORA Reasoning',
    artifactName: 'DeepSeek-R1-Distill-Qwen-7B-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'MIT',
    parameterCount: '7.6B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 4680,
    requiredRamMB: 7000,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-7B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-7B-Q4_K_M.gguf',
    languages: ['en', 'zh', 'hi', 'de', 'fr', 'es'],
    capabilities: ['chain_of_thought', 'math', 'logic', 'planning'],
    version: '1.0.0',
  ),
  NexoraModelProfile(
    id: 'nexora-coding-7b',
    tierName: 'NEXORA Coding',
    artifactName: 'Qwen2.5-Coder-7B-Instruct-Q4_K_M.gguf',
    weightOrigin: WeightOrigin.importedBaseWeight,
    license: 'Apache-2.0',
    parameterCount: '7.6B',
    quantization: 'Q4_K_M',
    downloadSizeMB: 4680,
    requiredRamMB: 6800,
    contextLength: 32768,
    sha256: 'VERIFY_FROM_UPSTREAM_MANIFEST',
    downloadUrl: 'https://huggingface.co/Qwen/Qwen2.5-Coder-7B-Instruct-GGUF/resolve/main/qwen2.5-coder-7b-instruct-q4_k_m.gguf',
    languages: ['en', 'python', 'javascript', 'typescript', 'java', 'cpp', 'rust', 'sql'],
    capabilities: ['coding', 'debugging', 'refactoring', 'architecture'],
    version: '1.0.0',
  ),
];
