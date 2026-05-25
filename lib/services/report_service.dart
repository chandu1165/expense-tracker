import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;

import '../providers/app_state.dart';
import '../utils/money.dart';
import 'file_exporter.dart';

class ReportService {
  static String buildCsv(AppState state) {
    final rows = <List<String>>[
      [
        'Date',
        'Type',
        'Title',
        'Category',
        'Amount',
        'Payment Method',
        'Notes',
      ],
      ...state.transactions.map((transaction) {
        return [
          DateFormat('yyyy-MM-dd').format(transaction.date),
          transaction.type.name,
          transaction.title,
          transaction.category,
          transaction.amount.toStringAsFixed(2),
          transaction.paymentMethod,
          transaction.notes,
        ];
      }),
    ];
    return rows.map((row) => row.map(_csvCell).join(',')).join('\n');
  }

  static Future<String> exportCsv(AppState state) {
    final fileName = 'expense_tracker_${_stamp()}.csv';
    return FileExporter.saveText(
      fileName: fileName,
      content: buildCsv(state),
      mimeType: 'text/csv',
    );
  }

  static Future<String> exportPdf(AppState state) async {
    final bytes = await buildPdf(state);
    return FileExporter.saveBytes(
      fileName: 'expense_report_${_stamp()}.pdf',
      bytes: bytes,
      mimeType: 'application/pdf',
    );
  }

  static Future<Uint8List> buildPdf(AppState state) async {
    final doc = pw.Document();
    final recent = state.recentTransactions;

    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Expense Tracker Report',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Generated on ${DateFormat.yMMMMd().format(DateTime.now())}'),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: const ['Metric', 'Value'],
            data: [
              [
                'Total balance',
                formatMoney(state.totalBalance, state.currency),
              ],
              ['Income', formatMoney(state.totalIncome, state.currency)],
              ['Expenses', formatMoney(state.totalExpenses, state.currency)],
              ['Savings', formatMoney(state.savings, state.currency)],
              [
                'Budget used',
                formatMoney(state.monthlyBudgetUsed, state.currency),
              ],
              ['Highest category', state.highestExpenseCategory],
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Recent transactions',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const ['Date', 'Type', 'Title', 'Category', 'Amount'],
            data: recent.map((transaction) {
              return [
                DateFormat.MMMd().format(transaction.date),
                transaction.type.name,
                transaction.title,
                transaction.category,
                formatMoney(transaction.amount, state.currency),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static String _csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _stamp() {
    return DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
  }
}
