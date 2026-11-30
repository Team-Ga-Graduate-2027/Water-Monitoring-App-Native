import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterapp/models/device_connection.dart';
import 'package:flutterapp/screens/settings_screen.dart';

void main() {
  testWidgets('settings opens device information and connection controls', (
    tester,
  ) async {
    DeviceConnection.connected.value = true;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SettingsScreen())),
    );

    await tester.tap(find.text('Information & Connection'));
    await tester.pumpAndSettle();
    expect(find.text('Device Information'), findsOneWidget);
    expect(find.text('Sensors Used'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);

    await tester.ensureVisible(find.textContaining(DeviceConnection.deviceId));
    await tester.pumpAndSettle();
    expect(find.textContaining(DeviceConnection.deviceId), findsOneWidget);
    await tester.ensureVisible(find.text('Disconnect Device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disconnect Device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disconnect').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Disconnected'));
    await tester.pumpAndSettle();
    expect(find.text('Disconnected'), findsOneWidget);

    await tester.ensureVisible(find.text('Connect Device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Connect Device'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Connected'));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);
  });

  testWidgets('settings opens the full About page', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SettingsScreen())),
    );

    await tester.tap(find.text('About Salin-Suri'));
    await tester.pumpAndSettle();

    expect(find.text('About the Application'), findsOneWidget);
    expect(find.text('Our Purpose'), findsOneWidget);
    expect(find.text('Monitored Parameters'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Important Notice'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Important Notice'), findsOneWidget);
    expect(
      find.textContaining('do not establish that water is safe'),
      findsOneWidget,
    );
  });
}
