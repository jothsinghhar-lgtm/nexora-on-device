import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_app/core/download_manager.dart';
import 'package:nexora_app/core/hardware_guard.dart';
import 'package:nexora_app/core/memory_store.dart';
import 'package:nexora_app/models/model_catalog.dart';

void main() {
  test('HardwareGuard blocks model when RAM is insufficient even with ample storage', () {
    final advanced = kNexoraModelCatalog.firstWhere((m) => m.id == 'nexora-advanced-7b');
    const hw = DeviceHardwareInfo(
      availableRamMB: 3000,
      availableStorageMB: 100000,
      abi: 'arm64-v8a',
      hasGpuAcceleration: false,
    );
    final report = HardwareGuard.evaluate(advanced, hw);
    expect(report.status, CompatibilityStatus.insufficientRam);
    expect(report.canLoad, isFalse);
  });

  test('HardwareGuard allows NEXORA Mini on 4GB RAM arm64 device', () {
    final mini = kNexoraModelCatalog.firstWhere((m) => m.id == 'nexora-mini-1.5b');
    const hw = DeviceHardwareInfo(
      availableRamMB: 4096,
      availableStorageMB: 10000,
      abi: 'arm64-v8a',
      hasGpuAcceleration: false,
    );
    final report = HardwareGuard.evaluate(mini, hw);
    expect(report.status, CompatibilityStatus.compatible);
    expect(report.canDownload, isTrue);
    expect(report.canLoad, isTrue);
  });

  test('DownloadManager supports start, pause, resume, cancel and SHA-256 verify', () {
    final dm = DownloadManager();
    dm.start('nexora-mini-1.5b', totalBytes: 1000);
    expect(dm.taskFor('nexora-mini-1.5b').state, DownloadState.downloading);
    dm.pause('nexora-mini-1.5b');
    expect(dm.taskFor('nexora-mini-1.5b').state, DownloadState.paused);
    dm.resume('nexora-mini-1.5b');
    expect(dm.taskFor('nexora-mini-1.5b').state, DownloadState.downloading);
    dm.cancel('nexora-mini-1.5b');
    expect(dm.taskFor('nexora-mini-1.5b').state, DownloadState.cancelled);

    final hash = DownloadManager.computeSha256ForString('nexora-weights-test');
    expect(dm.verifyBytes('nexora-weights-test'.codeUnits, hash), isTrue);
    expect(dm.verifyBytes('corrupted'.codeUnits, hash), isFalse);
  });

  test('NexoraMemoryStore remembers, searches, forgets and clears entries', () {
    final mem = NexoraMemoryStore();
    mem.remember('1', 'User prefers Punjabi and English');
    mem.remember('2', 'Fire theme enabled');
    expect(mem.search('punjabi').length, 1);
    mem.forget('1');
    expect(mem.entries.length, 1);
    mem.clearAll();
    expect(mem.entries, isEmpty);
  });
}
