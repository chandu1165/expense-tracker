import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../services/file_exporter.dart';
import '../services/report_service.dart';
import '../utils/money.dart';
import '../widgets/section_header.dart';
import 'insights_screen.dart';
import 'quick_entry_screen.dart';
import 'reminders_screen.dart';
import 'security_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Text(
                'C',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chandu',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Secure offline-first finance workspace',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Wallet accounts'),
        const SizedBox(height: 10),
        ...state.accounts.map(
          (account) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: account.color.withValues(alpha: 0.14),
                  child: Icon(account.icon, color: account.color),
                ),
                title: Text(
                  account.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Transaction history enabled'),
                trailing: Text(
                  formatMoney(account.initialBalance, state.currency),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Preferences'),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Dark mode'),
                subtitle: const Text('Black, purple, and cyan theme'),
                value: state.isDarkMode,
                onChanged: (_) => state.toggleTheme(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.currency_exchange),
                title: const Text('Currency'),
                subtitle: Text(state.currency.code),
                trailing: DropdownButton<AppCurrency>(
                  value: state.currency,
                  underline: const SizedBox.shrink(),
                  items: AppCurrency.values
                      .map(
                        (currency) => DropdownMenuItem(
                          value: currency,
                          child: Text('${currency.symbol} ${currency.code}'),
                        ),
                      )
                      .toList(),
                  onChanged: (currency) {
                    if (currency != null) state.setCurrency(currency);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Security and reminders'),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              _FeatureTile(
                icon: Icons.lock,
                title: 'PIN protection',
                subtitle: state.hasPin ? 'Enabled' : 'Set a 4 digit app PIN',
                status: state.hasPin ? 'Active' : 'Setup',
                color: const Color(0xFF22C55E),
                onTap: () => _open(context, const SecurityScreen()),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.fingerprint,
                title: 'Fingerprint authentication',
                subtitle:
                    'Native biometric setup required; PIN fallback works now',
                status: 'Native',
                color: const Color(0xFFA78BFA),
                onTap: () => _open(context, const SecurityScreen()),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.notifications_active,
                title: 'Bill due reminders',
                subtitle:
                    '${state.reminders.where((item) => !item.isDone).length} active reminders',
                status: 'Local',
                color: const Color(0xFFF59E0B),
                onTap: () => _open(context, const RemindersScreen()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Exports and smart tools'),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              _FeatureTile(
                icon: Icons.picture_as_pdf,
                title: 'PDF reports',
                subtitle: 'Download a monthly finance PDF',
                status: 'Ready',
                color: const Color(0xFFEF4444),
                onTap: () => _exportPdf(context),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.table_chart,
                title: 'Excel / CSV export',
                subtitle: 'Download spreadsheet-ready transactions',
                status: 'Ready',
                color: const Color(0xFF06B6D4),
                onTap: () => _exportCsv(context),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.auto_awesome,
                title: 'AI insights',
                subtitle: 'Local spending analysis and suggestions',
                status: 'Smart',
                color: const Color(0xFFA78BFA),
                onTap: () => _open(context, const InsightsScreen()),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.mic,
                title: 'Voice entry',
                subtitle: 'Type spoken-style expense phrases',
                status: 'Quick',
                color: const Color(0xFF14B8A6),
                onTap: () => _open(
                  context,
                  const QuickEntryScreen(mode: QuickEntryMode.voice),
                ),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.document_scanner,
                title: 'Receipt scanner',
                subtitle: 'Paste receipt text and create an expense',
                status: 'Text',
                color: const Color(0xFF2563EB),
                onTap: () => _open(
                  context,
                  const QuickEntryScreen(mode: QuickEntryMode.receipt),
                ),
              ),
              const Divider(height: 1),
              _FeatureTile(
                icon: Icons.cloud_sync,
                title: 'Backup / cloud sync',
                subtitle:
                    'Download local backup JSON; Firebase can be added later',
                status: 'Backup',
                color: const Color(0xFF22C55E),
                onTap: () => _exportBackup(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _exportPdf(BuildContext context) async {
    final state = context.read<AppState>();
    final path = await ReportService.exportPdf(state);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('PDF report saved: $path')));
  }

  Future<void> _exportCsv(BuildContext context) async {
    final state = context.read<AppState>();
    final path = await ReportService.exportCsv(state);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('CSV export saved: $path')));
  }

  Future<void> _exportBackup(BuildContext context) async {
    final backup = context.read<AppState>().createBackupJson();
    await Clipboard.setData(ClipboardData(text: backup));
    final path = await FileExporter.saveText(
      fileName: 'expense_tracker_backup.json',
      content: backup,
      mimeType: 'application/json',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Backup downloaded and copied: $path')),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      minVerticalPadding: 14,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
