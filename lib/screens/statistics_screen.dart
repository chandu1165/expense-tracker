import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/app_state.dart';
import '../utils/money.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'transaction_details_screen.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Statistics',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          'Daily trends, category breakdown, search, filters, and reports.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Monthly comparison'),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: _MonthlyLineChart(values: state.monthlyComparison),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Category-wise breakdown'),
                const SizedBox(height: 12),
                if (state.categoryTotals.isEmpty)
                  const EmptyState(
                    icon: Icons.insights,
                    title: 'No analytics yet',
                    message: 'Add expenses to unlock charts.',
                  )
                else
                  ...state.categoryTotals.entries.map((entry) {
                    final category = categoryByName(entry.key);
                    final percent = entry.value / state.monthlyBudgetUsed;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                category.icon,
                                color: category.color,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(formatMoney(entry.value, state.currency)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: percent.clamp(0, 1),
                            color: category.color,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 4),
                Text(
                  'Highest expense category: ${state.highestExpenseCategory}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Filters(state: state),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Transactions'),
        const SizedBox(height: 10),
        if (state.filteredTransactions.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No matching transactions',
            message: 'Try another category, date, amount, or search term.',
          )
        else
          ...state.filteredTransactions.map(
            (transaction) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TransactionTile(
                transaction: transaction,
                currency: state.currency,
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        TransactionDetailsScreen(transaction: transaction),
                  ),
                ),
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AddTransactionScreen(transaction: transaction),
                  ),
                ),
                onDelete: () => state.deleteTransaction(transaction.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthlyLineChart extends StatelessWidget {
  const _MonthlyLineChart({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return LineChart(
      LineChartData(
        minY: 0,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index > 5) return const SizedBox.shrink();
                final month = DateTime(now.year, now.month - 5 + index);
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat.MMM().format(month),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 4,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.12),
            ),
            spots: List.generate(
              values.length,
              (index) => FlSpot(index.toDouble(), values[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search expenses',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: state.setQuery,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.categoryFilter,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      const DropdownMenuItem(value: 'All', child: Text('All')),
                      ...expenseCategories.map(
                        (category) => DropdownMenuItem(
                          value: category.name,
                          child: Text(category.name),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        state.setCategoryFilter(value ?? 'All'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.sortMode,
                    decoration: const InputDecoration(labelText: 'Sort'),
                    items: const [
                      DropdownMenuItem(value: 'Newest', child: Text('Newest')),
                      DropdownMenuItem(
                        value: 'Highest',
                        child: Text('Highest'),
                      ),
                      DropdownMenuItem(value: 'Lowest', child: Text('Lowest')),
                    ],
                    onChanged: (value) => state.setSortMode(value ?? 'Newest'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
