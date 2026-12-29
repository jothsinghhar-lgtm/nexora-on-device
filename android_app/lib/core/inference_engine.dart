/// NEXORA On-Device Inference Engine contract.
/// Strictly internal on-device inference — zero external cloud support.
enum InferenceMode {
  localOnDevice,
}

class InferenceLoadResult {
  final bool success;
  final String message;

  const InferenceLoadResult({required this.success, required this.message});
}

abstract class OnDeviceInferenceEngine {
  bool get isLoaded;
  String? get activeModelId;
  InferenceMode get mode;

  Future<InferenceLoadResult> loadModel({
    required String modelId,
    required String localGgufPath,
    required int contextLength,
    required int threads,
    bool enableGpu = false,
  });

  Stream<String> generateStream({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
  });

  void cancelGeneration();

  Future<void> unloadModel();
}

/// Safe stub reported transparently when native llama.cpp is not yet bundled.
class UnbundledLlamaEngine implements OnDeviceInferenceEngine {
  @override
  bool get isLoaded => false;

  @override
  String? get activeModelId => null;

  @override
  InferenceMode get mode => InferenceMode.localOnDevice;

  @override
  Future<InferenceLoadResult> loadModel({
    required String modelId,
    required String localGgufPath,
    required int contextLength,
    required int threads,
    bool enableGpu = false,
  }) async {
    return const InferenceLoadResult(
      success: false,
      message: 'Native llama.cpp library is not yet bundled in this build. No silent cloud fallback used.',
    );
  }

  @override
  Stream<String> generateStream({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
  }) async* {
    throw StateError('No local model loaded. Download and verify a GGUF artifact first.');
  }

  @override
  void cancelGeneration() {}

  @override
  Future<void> unloadModel() async {}
}
