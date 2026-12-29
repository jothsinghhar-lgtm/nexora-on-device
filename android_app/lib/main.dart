import 'package:flutter/material.dart';
import 'core/download_manager.dart';
import 'core/hardware_guard.dart';
import 'core/inference_engine.dart';
import 'models/model_catalog.dart';
import 'screens/chat_screen.dart';
import 'screens/training_lab_screen.dart';
import 'theme/fire_theme.dart';
import 'widgets/ember_particles.dart';
import 'widgets/nexora_core_visualizer.dart';

void main() {
  runApp(const NexoraApp());
}

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXORA',
      debugShowCheckedModeBanner: false,
      theme: NexoraFireTheme.darkTheme(),
      home: const NexoraShell(),
    );
  }
}

class NexoraShell extends StatefulWidget {
  const NexoraShell({super.key});

  @override
  State<NexoraShell> createState() => _NexoraShellState();
}

class _NexoraShellState extends State<NexoraShell> {
  int _selectedIndex = 2; // Open on Model Marketplace to highlight on-device core
  final DownloadManager _downloads = DownloadManager();

  // Example baseline hardware profile (replaced by platform channel on device).
  final DeviceHardwareInfo _hardware = const DeviceHardwareInfo(
    availableRamMB: 6144,
    availableStorageMB: 24576,
    abi: 'arm64-v8a',
    hasGpuAcceleration: false,
  );

  static const List<({String label, IconData icon})> _navItems = [
    (label: 'Home', icon: Icons.home_outlined),
    (label: 'AI Chat', icon: Icons.local_fire_department_outlined),
    (label: 'Model Marketplace', icon: Icons.download_for_offline_outlined),
    (label: 'Agents', icon: Icons.hub_outlined),
    (label: 'Memory', icon: Icons.psychology_outlined),
    (label: 'Knowledge', icon: Icons.menu_book_outlined),
    (label: 'Training Lab', icon: Icons.science_outlined),
    (label: 'Developer Studio', icon: Icons.code_outlined),
    (label: 'Settings', icon: Icons.settings_outlined),
    (label: 'Administration', icon: Icons.admin_panel_settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final current = _navItems[_selectedIndex];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: NexoraFireTheme.moltenGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.local_fire_department, color: Colors.black, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('NEXORA', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2.0)),
            const SizedBox(width: 12),
            Text(
              current.label.toUpperCase(),
              style: const TextStyle(fontSize: 12, color: NexoraFireTheme.amberGold, letterSpacing: 1.4),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Chip(
              label: Text('OFFLINE-FIRST', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              backgroundColor: Color(0xFF28140C),
              side: BorderSide(color: NexoraFireTheme.fireOrange),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: NexoraFireTheme.charcoal,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
              decoration: const BoxDecoration(gradient: NexoraFireTheme.cardGlowGradient),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEXORA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                  SizedBox(height: 4),
                  Text('Independent On-Device AI', style: TextStyle(color: NexoraFireTheme.ashText, fontSize: 12)),
                ],
              ),
            ),
            for (var i = 0; i < _navItems.length; i++)
              ListTile(
                leading: Icon(
                  _navItems[i].icon,
                  color: i == _selectedIndex ? NexoraFireTheme.fireOrange : NexoraFireTheme.ashText,
                ),
                title: Text(
                  _navItems[i].label,
                  style: TextStyle(
                    color: i == _selectedIndex ? NexoraFireTheme.flameText : NexoraFireTheme.ashText,
                    fontWeight: i == _selectedIndex ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                selected: i == _selectedIndex,
                selectedTileColor: const Color(0xFF26140D),
                onTap: () {
                  setState(() => _selectedIndex = i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: EmberParticlesBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: switch (_selectedIndex) {
              1 => NexoraChatScreen(engine: UnbundledLlamaEngine()),
              2 => _buildMarketplace(),
              6 => const TrainingLabScreen(),
              _ => _buildModulePlaceholder(current.label),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMarketplace() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: NexoraFireTheme.cardGlowGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: NexoraFireTheme.emberBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.memory, color: NexoraFireTheme.amberGold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Device Guard: ${_hardware.availableRamMB} MB RAM • ${_hardware.availableStorageMB} MB free • ${_hardware.abi}',
                  style: const TextStyle(color: NexoraFireTheme.flameText, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final model in kNexoraModelCatalog) _buildModelCard(model),
      ],
    );
  }

  Widget _buildModelCard(NexoraModelProfile model) {
    final report = HardwareGuard.evaluate(model, _hardware);
    final task = _downloads.taskFor(model.id, totalBytes: model.downloadSizeMB * 1024 * 1024);

    final badgeColor = switch (report.status) {
      CompatibilityStatus.compatible => Colors.greenAccent,
      CompatibilityStatus.slowWarning => NexoraFireTheme.amberGold,
      CompatibilityStatus.insufficientRam ||
      CompatibilityStatus.insufficientStorage ||
      CompatibilityStatus.unsupportedAbi =>
        NexoraFireTheme.magmaRed,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(model.tierName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                Text(model.parameterCount, style: const TextStyle(color: NexoraFireTheme.fireOrange, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${model.artifactName} • ${model.quantization} • ${model.license}',
              style: const TextStyle(color: NexoraFireTheme.ashText, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              model.originLabel,
              style: const TextStyle(color: NexoraFireTheme.amberGold, fontSize: 11, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              'Size: ${model.downloadSizeMB} MB  •  RAM: ${model.requiredRamMB} MB  •  Context: ${model.contextLength}',
              style: const TextStyle(fontSize: 12, color: NexoraFireTheme.flameText),
            ),
            const SizedBox(height: 6),
            Text(report.message, style: TextStyle(fontSize: 12, color: badgeColor)),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: report.canDownload
                      ? () => setState(() => _downloads.start(model.id, totalBytes: model.downloadSizeMB * 1024 * 1024))
                      : null,
                  style: FilledButton.styleFrom(backgroundColor: NexoraFireTheme.fireOrange, foregroundColor: Colors.black),
                  icon: const Icon(Icons.download, size: 18),
                  label: Text(task.state == DownloadState.downloading ? 'Downloading…' : 'Download'),
                ),
                const SizedBox(width: 8),
                if (task.state == DownloadState.downloading)
                  OutlinedButton(
                    onPressed: () => setState(() => _downloads.pause(model.id)),
                    child: const Text('Pause'),
                  ),
                if (task.state == DownloadState.paused)
                  OutlinedButton(
                    onPressed: () => setState(() => _downloads.resume(model.id)),
                    child: const Text('Resume'),
                  ),
                if (task.state == DownloadState.downloading || task.state == DownloadState.paused)
                  TextButton(
                    onPressed: () => setState(() => _downloads.cancel(model.id)),
                    child: const Text('Cancel', style: TextStyle(color: NexoraFireTheme.magmaRed)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModulePlaceholder(String label) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const NexoraCoreVisualizer(state: CoreActivityState.idle, size: 120),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'No fake metrics or silent cloud fallback. Connect a verified local GGUF artifact via the Model Marketplace.',
              textAlign: TextAlign.center,
              style: TextStyle(color: NexoraFireTheme.ashText),
            ),
          ],
        ),
      ),
    );
  }
}
