import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('AI insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Smart spending analysis',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'These insights are generated locally from your transactions and budgets.',
          ),
          const SizedBox(height: 16),
          ...state.aiInsights.map(
            (insight) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(
                    Icons.auto_awesome,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(insight),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
