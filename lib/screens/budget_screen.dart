import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/app_state.dart';
import '../utils/money.dart';
import '../widgets/section_header.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final usedPercent = state.monthlyBudgetUsed / state.monthlyBudget;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Budget',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          'Plan monthly limits and track budget exceeded alerts.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          color: usedPercent > 1
              ? const Color(0xFFB91C1C)
              : Theme.of(context).colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Monthly budget',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatMoney(state.monthlyBudgetUsed, state.currency)} / ${formatMoney(state.monthlyBudget, state.currency)} used',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: usedPercent.clamp(0, 1),
                  minHeight: 8,
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      _editMonthlyBudget(context, state.monthlyBudget),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit monthly budget'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Category budgets'),
        const SizedBox(height: 10),
        ...expenseCategories.map((category) {
          final budget = state.budgetFor(category.name);
          final used = state.budgetUsed(category.name);
          final percent = used / budget.limit;
          final exceeded = percent > 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: category.color.withValues(
                            alpha: 0.14,
                          ),
                          child: Icon(
                            category.icon,
                            color: category.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${formatMoney(used, state.currency)} / ${formatMoney(budget.limit, state.currency)} used',
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit budget',
                          onPressed: () => _editCategoryBudget(
                            context,
                            category.name,
                            budget.limit,
                          ),
                          icon: const Icon(Icons.tune),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: percent.clamp(0, 1),
                      color: exceeded
                          ? const Color(0xFFDC2626)
                          : category.color,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    if (exceeded) ...[
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: Color(0xFFDC2626),
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Budget exceeded',
                            style: TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _editMonthlyBudget(BuildContext context, double current) async {
    final value = await _askForAmount(context, 'Monthly budget', current);
    if (value != null && context.mounted) {
      await context.read<AppState>().setMonthlyBudget(value);
    }
  }

  Future<void> _editCategoryBudget(
    BuildContext context,
    String category,
    double current,
  ) async {
    final value = await _askForAmount(context, '$category budget', current);
    if (value != null && context.mounted) {
      await context.read<AppState>().setBudget(category, value);
    }
  }

  Future<double?> _askForAmount(
    BuildContext context,
    String title,
    double current,
  ) async {
    final controller = TextEditingController(text: current.toStringAsFixed(0));
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                Navigator.of(context).pop(amount);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
