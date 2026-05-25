import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/app_state.dart';
import '../utils/money.dart';
import '../widgets/empty_state.dart';
import '../widgets/metric_card.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';
import 'transaction_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, Chandu',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Here is your money snapshot for this month.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Theme',
                      onPressed: state.toggleTheme,
                      icon: Icon(
                        state.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Total balance',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'This month',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          alignment: Alignment.centerLeft,
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatMoney(state.totalBalance, state.currency),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        LinearProgressIndicator(
                          value: (state.monthlyBudgetUsed / state.monthlyBudget)
                              .clamp(0, 1),
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${formatMoney(state.monthlyBudgetUsed, state.currency)} used of ${formatMoney(state.monthlyBudget, state.currency)} budget',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              state.remainingBudget >= 0
                                  ? '${formatMoney(state.remainingBudget, state.currency)} left'
                                  : '${formatMoney(state.remainingBudget.abs(), state.currency)} over',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SmartSuggestionCard(state: state),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 980;
                    final cards = [
                      MetricCard(
                        title: 'Income',
                        value: formatMoney(state.totalIncome, state.currency),
                        icon: Icons.south_west,
                        color: const Color(0xFF16A34A),
                        subtitle: 'Monthly',
                      ),
                      MetricCard(
                        title: 'Expenses',
                        value: formatMoney(state.totalExpenses, state.currency),
                        icon: Icons.north_east,
                        color: const Color(0xFFDC2626),
                        subtitle: 'All time',
                      ),
                      MetricCard(
                        title: 'Savings',
                        value: formatMoney(state.savings, state.currency),
                        icon: Icons.savings,
                        color: const Color(0xFF2563EB),
                        subtitle: state.savings >= 0 ? 'Positive' : 'Review',
                      ),
                    ];
                    return GridView.count(
                      crossAxisCount: wide ? 3 : 1,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: wide ? 3.8 : 4.2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: cards,
                    );
                  },
                ),
                const SizedBox(height: 22),
                const SectionHeader(title: 'Expense analytics'),
                const SizedBox(height: 10),
                _AnalyticsPreview(state: state),
                const SizedBox(height: 22),
                const SectionHeader(title: 'Recent transactions'),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        if (state.recentTransactions.isEmpty)
          const SliverFillRemaining(
            child: EmptyState(
              icon: Icons.receipt_long,
              title: 'No expenses added yet.',
              message: 'Add your first transaction to start tracking.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.separated(
              itemBuilder: (context, index) {
                final transaction = state.recentTransactions[index];
                return TransactionTile(
                  transaction: transaction,
                  currency: state.currency,
                  onOpen: () => _openDetails(context, transaction),
                  onEdit: () => _editTransaction(context, transaction),
                  onDelete: () => state.deleteTransaction(transaction.id),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemCount: state.recentTransactions.length,
            ),
          ),
      ],
    );
  }

  void _editTransaction(BuildContext context, MoneyTransaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }

  void _openDetails(BuildContext context, MoneyTransaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailsScreen(transaction: transaction),
      ),
    );
  }
}

class _SmartSuggestionCard extends StatelessWidget {
  const _SmartSuggestionCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.secondary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.auto_awesome, color: colorScheme.secondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.smartSuggestionTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.smartSuggestion,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsPreview extends StatelessWidget {
  const _AnalyticsPreview({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final totals = state.categoryTotals;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 720;
        final pie = SizedBox(
          height: 240,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: totals.isEmpty
                  ? const EmptyState(
                      icon: Icons.pie_chart,
                      title: 'No chart data',
                      message: 'Add expenses to see category analytics.',
                    )
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 44,
                        sections: totals.entries.map((entry) {
                          final category = categoryByName(entry.key);
                          return PieChartSectionData(
                            value: entry.value,
                            title: entry.key,
                            color: category.color,
                            radius: 72,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ),
        );
        final bars = SizedBox(
          height: 240,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  barGroups: List.generate(state.weeklySpending.length, (
                    index,
                  ) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: state.weeklySpending[index],
                          color: Theme.of(context).colorScheme.secondary,
                          width: 18,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: pie),
              const SizedBox(width: 10),
              Expanded(child: bars),
            ],
          );
        }
        return Column(children: [pie, const SizedBox(height: 10), bars]);
      },
    );
  }
}
