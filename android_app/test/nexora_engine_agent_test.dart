import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_app/core/agent_orchestrator.dart';
import 'package:nexora_app/core/inference_engine.dart';

void main() {
  test('UnbundledLlamaEngine defaults to localOnDevice and never fakes inference', () async {
    final engine = UnbundledLlamaEngine();
    expect(engine.mode, InferenceMode.localOnDevice);
    expect(engine.isLoaded, isFalse);

    final result = await engine.loadModel(
      modelId: 'nexora-mini-1.5b',
      localGgufPath: '/data/local/tmp/model.gguf',
      contextLength: 4096,
      threads: 4,
    );
    expect(result.success, isFalse);
    expect(result.message, contains('No silent cloud fallback'));
  });

  test('AgentOrchestrator allows local memory search silently but gates network tools', () {
    final agent = AgentOrchestrator();
    expect(agent.canExecuteSilently('memory.search'), isTrue);
    expect(agent.canExecuteSilently('files.read'), isFalse);
    expect(agent.canExecuteSilently('web.search'), isFalse);
    expect(agent.canExecuteSilently('unknown.tool'), isFalse);
  });
}
