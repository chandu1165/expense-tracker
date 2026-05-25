import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';

class QuickEntryScreen extends StatefulWidget {
  const QuickEntryScreen({super.key, required this.mode});

  final QuickEntryMode mode;

  @override
  State<QuickEntryScreen> createState() => _QuickEntryScreenState();
}

enum QuickEntryMode { voice, receipt }

class _QuickEntryScreenState extends State<QuickEntryScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVoice = widget.mode == QuickEntryMode.voice;
    return Scaffold(
      appBar: AppBar(title: Text(isVoice ? 'Voice entry' : 'Receipt scanner')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isVoice ? Icons.mic : Icons.document_scanner,
                    color: Theme.of(context).colorScheme.primary,
                    size: 34,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isVoice
                        ? 'Type a spoken-style expense'
                        : 'Paste receipt text',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isVoice
                        ? 'Example: food 250 lunch with friends'
                        : 'The scanner finds the largest amount and creates a shopping expense.',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _controller,
                    minLines: isVoice ? 2 : 6,
                    maxLines: isVoice ? 3 : 10,
                    decoration: InputDecoration(
                      labelText: isVoice ? 'Expense phrase' : 'Receipt text',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check),
                    label: Text(isVoice ? 'Add expense' : 'Scan and add'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    try {
      if (widget.mode == QuickEntryMode.voice) {
        await context.read<AppState>().quickVoiceEntry(_controller.text);
      } else {
        await context.read<AppState>().addReceiptFromText(_controller.text);
      }
      if (!mounted) return;
      _controller.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Expense added.')));
    } on ArgumentError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
  }
}
