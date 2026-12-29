import 'dart:convert';
import 'package:crypto/crypto.dart';

enum DownloadState {
  idle,
  downloading,
  paused,
  verifying,
  installed,
  cancelled,
  failed,
}

class ModelDownloadTask {
  final String modelId;
  final int totalBytes;
  int downloadedBytes;
  DownloadState state;
  String? errorMessage;
  String? localPath;

  ModelDownloadTask({
    required this.modelId,
    required this.totalBytes,
    this.downloadedBytes = 0,
    this.state = DownloadState.idle,
    this.errorMessage,
    this.localPath,
  });

  double get progress => totalBytes <= 0 ? 0.0 : (downloadedBytes / totalBytes).clamp(0.0, 1.0);
}

/// Resumable download & SHA-256 verification state manager.
class DownloadManager {
  final Map<String, ModelDownloadTask> _tasks = {};

  ModelDownloadTask taskFor(String modelId, {int totalBytes = 0}) {
    return _tasks.putIfAbsent(
      modelId,
      () => ModelDownloadTask(modelId: modelId, totalBytes: totalBytes),
    );
  }

  void start(String modelId, {required int totalBytes}) {
    final task = taskFor(modelId, totalBytes: totalBytes);
    if (task.state == DownloadState.installed) return;
    task.state = DownloadState.downloading;
    task.errorMessage = null;
  }

  void pause(String modelId) {
    final task = _tasks[modelId];
    if (task != null && task.state == DownloadState.downloading) {
      task.state = DownloadState.paused;
    }
  }

  void resume(String modelId) {
    final task = _tasks[modelId];
    if (task != null && task.state == DownloadState.paused) {
      task.state = DownloadState.downloading;
    }
  }

  void cancel(String modelId) {
    final task = _tasks[modelId];
    if (task != null) {
      task.state = DownloadState.cancelled;
      task.downloadedBytes = 0;
      task.localPath = null;
    }
  }

  void deleteInstalled(String modelId) {
    final task = _tasks[modelId];
    if (task != null) {
      task.state = DownloadState.idle;
      task.downloadedBytes = 0;
      task.localPath = null;
      task.errorMessage = null;
    }
  }

  /// Verifies integrity of downloaded bytes against expected SHA-256 digest.
  bool verifyBytes(List<int> bytes, String expectedSha256) {
    final digest = sha256.convert(bytes).toString().toLowerCase();
    return digest == expectedSha256.trim().toLowerCase();
  }

  static String computeSha256ForString(String content) {
    return sha256.convert(utf8.encode(content)).toString();
  }
}
