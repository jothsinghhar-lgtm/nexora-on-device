import '../models/model_catalog.dart';

class DeviceHardwareInfo {
  final int availableRamMB;
  final int availableStorageMB;
  final String abi;
  final bool hasGpuAcceleration;

  const DeviceHardwareInfo({
    required this.availableRamMB,
    required this.availableStorageMB,
    required this.abi,
    required this.hasGpuAcceleration,
  });
}

enum CompatibilityStatus {
  compatible,
  slowWarning,
  insufficientRam,
  insufficientStorage,
  unsupportedAbi,
}

class CompatibilityReport {
  final CompatibilityStatus status;
  final String message;

  const CompatibilityReport({
    required this.status,
    required this.message,
  });

  bool get canDownload => status != CompatibilityStatus.insufficientStorage && status != CompatibilityStatus.unsupportedAbi;
  bool get canLoad => status == CompatibilityStatus.compatible || status == CompatibilityStatus.slowWarning;
}

/// Hardware protection guard: never assumes storage capacity implies sufficient RAM.
class HardwareGuard {
  static const double storageHeadroomMultiplier = 1.25;

  static CompatibilityReport evaluate(NexoraModelProfile model, DeviceHardwareInfo hw) {
    if (hw.abi != 'arm64-v8a' && hw.abi != 'x86_64') {
      return CompatibilityReport(
        status: CompatibilityStatus.unsupportedAbi,
        message: 'ABI ${hw.abi} is not recommended for GGUF inference. Use arm64-v8a.',
      );
    }

    final requiredStorageMB = (model.downloadSizeMB * storageHeadroomMultiplier).ceil();
    if (hw.availableStorageMB < requiredStorageMB) {
      return CompatibilityReport(
        status: CompatibilityStatus.insufficientStorage,
        message: 'Need ${requiredStorageMB} MB free storage (includes 25% verification headroom); have ${hw.availableStorageMB} MB.',
      );
    }

    if (hw.availableRamMB < model.requiredRamMB) {
      return CompatibilityReport(
        status: CompatibilityStatus.insufficientRam,
        message: 'Insufficient RAM to load ${model.tierName}. Requires ${model.requiredRamMB} MB available RAM; have ${hw.availableRamMB} MB.',
      );
    }

    if (!hw.hasGpuAcceleration && model.requiredRamMB >= 6000) {
      return CompatibilityReport(
        status: CompatibilityStatus.slowWarning,
        message: 'Compatible on CPU only — expect slower token generation for ${model.parameterCount} parameters.',
      );
    }

    return CompatibilityReport(
      status: CompatibilityStatus.compatible,
      message: '${model.tierName} is compatible with this device.',
    );
  }
}
