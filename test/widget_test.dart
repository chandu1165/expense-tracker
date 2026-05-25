import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/providers/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Expense Tracker launches and reaches dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const ExpenseTrackerApp(),
      ),
    );

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Track Smart. Save More.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Chandu'), findsOneWidget);
    expect(find.text('Total balance'), findsOneWidget);
  });
}
