import 'package:flutter/material.dart';
import '../core/inference_engine.dart';
import '../theme/fire_theme.dart';
import '../widgets/nexora_core_visualizer.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final DateTime timestamp;

  _ChatMessage({required this.isUser, required this.text}) : timestamp = DateTime.now();
}

/// NEXORA Fire Theme AI Chat — strictly local-first, zero silent cloud routing.
class NexoraChatScreen extends StatefulWidget {
  final OnDeviceInferenceEngine engine;

  const NexoraChatScreen({super.key, required this.engine});

  @override
  State<NexoraChatScreen> createState() => _NexoraChatScreenState();
}

class _NexoraChatScreenState extends State<NexoraChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatMessage> _messages = [];
  CoreActivityState _activity = CoreActivityState.idle;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: text));
      if (!widget.engine.isLoaded) {
        _activity = CoreActivityState.idle;
        _messages.add(
          _ChatMessage(
            isUser: false,
            text:
                'No local model is currently loaded. Download and verify a GGUF artifact in the Model Marketplace. '
                'NEXORA will never silently route your prompt to a cloud API.',
          ),
        );
      } else {
        _activity = CoreActivityState.responding;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              NexoraCoreVisualizer(state: _activity, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.engine.isLoaded
                          ? 'Active: ${widget.engine.activeModelId}'
                          : 'No local model loaded',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      'Mode: Local On-Device • State: ${_activity.name.toUpperCase()}',
                      style: const TextStyle(color: NexoraFireTheme.ashText, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _messages.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NexoraCoreVisualizer(state: CoreActivityState.idle, size: 110),
                        SizedBox(height: 12),
                        Text('NEXORA Local Intelligence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 6),
                        Text(
                          'Ask anything once a verified GGUF model is loaded on device.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: NexoraFireTheme.ashText, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) {
                    final msg = _messages[i];
                    return Align(
                      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: const BoxConstraints(maxWidth: 420),
                        decoration: BoxDecoration(
                          color: msg.isUser ? const Color(0xFF33140A) : NexoraFireTheme.emberSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: msg.isUser ? NexoraFireTheme.fireOrange : NexoraFireTheme.emberBorder,
                          ),
                        ),
                        child: Text(msg.text, style: const TextStyle(fontSize: 14, color: NexoraFireTheme.flameText)),
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
          decoration: const BoxDecoration(
            color: NexoraFireTheme.charcoal,
            border: Border(top: BorderSide(color: NexoraFireTheme.emberBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Message NEXORA (local only)…',
                    hintStyle: const TextStyle(color: NexoraFireTheme.ashText),
                    filled: true,
                    fillColor: NexoraFireTheme.obsidian,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: NexoraFireTheme.emberBorder),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _send,
                style: IconButton.styleFrom(
                  backgroundColor: NexoraFireTheme.fireOrange,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
