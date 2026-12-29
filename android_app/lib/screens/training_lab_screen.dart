import 'package:flutter/material.dart';
import '../theme/fire_theme.dart';

/// Displays verified training run metrics only — never fabricates 1T progress.
class TrainingLabScreen extends StatelessWidget {
  const TrainingLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Latest Verified CPU Experiment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('Model: nexora_tiny_bigram_cpu_exp', style: TextStyle(color: NexoraFireTheme.amberGold, fontSize: 12)),
                SizedBox(height: 8),
                Text('Status: completed  •  Epochs: 15  •  Elapsed: 0.272s', style: TextStyle(fontSize: 13)),
                SizedBox(height: 4),
                Text('Initial Loss: 5.0156  →  Final Loss: 1.6466', style: TextStyle(fontSize: 13, color: Colors.greenAccent)),
                SizedBox(height: 8),
                Text(
                  'Checkpoint: training/checkpoints/tiny_exp_checkpoint.json\n'
                  'Corpus: EN, HI (Devanagari), PA (Gurmukhi), JA (Kana/Kanji), KO (Hangul)',
                  style: TextStyle(fontSize: 12, color: NexoraFireTheme.ashText),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Long-Term Target: 1T Sparse MoE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('Status: blueprint_not_trained', style: TextStyle(color: NexoraFireTheme.magmaRed, fontSize: 12, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(
                  'Config: training/configs/nexora_1t_moe_blueprint.json\n'
                  'Requires multi-node distributed GPU cluster. Never falsely labeled as trained weights.',
                  style: TextStyle(fontSize: 12, color: NexoraFireTheme.ashText),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
