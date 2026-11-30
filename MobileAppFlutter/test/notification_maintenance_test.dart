import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/models/notification_record.dart';
import 'package:flutterapp/screens/filter_history_screen.dart';
import 'package:flutterapp/screens/notifications_screen.dart';

void main() {
  testWidgets('maintenance history filters status and supports bulk actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MaintenanceHistoryScreen()),
    );

    await tester.tap(find.text('Completed').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance #135'), findsNothing);
    expect(find.text('Maintenance #134'), findsOneWidget);

    await tester.tap(find.text('Total'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select All'));
    await tester.pumpAndSettle();
    expect(find.text('Deselect All'), findsOneWidget);
    await tester.tap(find.byTooltip('Archive selected'));
    await tester.pumpAndSettle();
    expect(
      find.text('No maintenance records match these filters.'),
      findsOneWidget,
    );
  });

  testWidgets('filtration history selects records and shows paired report', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FiltrationHistoryScreen()));

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select All'));
    await tester.pumpAndSettle();
    expect(find.text('Deselect All'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit selection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filtration #135'));
    await tester.pumpAndSettle();
    expect(find.text('Filtration Report Summary'), findsOneWidget);
    expect(find.text('9.0 pH'), findsOneWidget);
    expect(find.text('6.5 pH'), findsOneWidget);
    expect(find.text('27.6 °C'), findsOneWidget);
    expect(find.text('27.3 °C'), findsOneWidget);
    expect(find.text('280 mg/L'), findsOneWidget);
    expect(find.text('180 mg/L'), findsOneWidget);
  });

  testWidgets('maintenance submit requires a choice and locks completion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: MaintenanceHistoryScreen()),
    );
    await tester.tap(find.text('Maintenance #135'));
    await tester.pumpAndSettle();

    var submit = find.widgetWithText(FilledButton, 'Submit');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await tester.tap(find.text('Yes, replacement completed'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsWidgets);
    expect(find.text('Confirmation'), findsOneWidget);
    expect(find.text('Submit'), findsNothing);
    expect(find.text('Yes, replacement completed'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance #135'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsWidgets);
    expect(find.textContaining('Recorded at '), findsOneWidget);
  });

  testWidgets('notifications swipe into archive and deleted folders', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
    expect(find.textContaining('measured 9.8'), findsOneWidget);

    await tester.drag(
      find.text('Pre-filtration pH Alert'),
      const Offset(500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pre-filtration pH Alert'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: NotificationFolderScreen(folder: NotificationFolder.archived),
      ),
    );
    expect(find.text('Pre-filtration pH Alert'), findsOneWidget);
    await tester.tap(find.byTooltip('Restore').first);
    await tester.pumpAndSettle();
    expect(find.text('No archived records.'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
    await tester.drag(
      find.text('Pre-filtration pH Alert'),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      const MaterialApp(
        home: NotificationFolderScreen(folder: NotificationFolder.deleted),
      ),
    );
    expect(find.text('Pre-filtration pH Alert'), findsOneWidget);
    await tester.tap(find.byTooltip('Restore').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Recently deleted records will appear here.'),
      findsOneWidget,
    );
  });
}
