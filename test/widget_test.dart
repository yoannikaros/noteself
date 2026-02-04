// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter/services.dart';
import 'package:journal/main.dart';
import 'package:journal/models/app_settings.dart';

void main() {
  setUpAll(() {
    // Initialize FFI
    sqfliteFfiInit();
    // Change the default factory
    databaseFactory = databaseFactoryFfi;

    // Mock PathProvider
    const MethodChannel channel = MethodChannel(
      'plugins.flutter.io/path_provider',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return '.';
        });
  });

  testWidgets('Journal app smoke test', (WidgetTester tester) async {
    // Create default settings
    final settings = AppSettings(
      themeMode: ThemeMode.system,
      reminderEnabled: false,
      reminderTime: const TimeOfDay(hour: 20, minute: 0),
    );

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(initialSettings: settings));

    // Verify that our title shows up.
    expect(find.text('My NoteSelf'), findsOneWidget);

    // Since the database is likely empty or uninitialized in this test environment,
    // we might see the loading spinner or the empty state.
    // Let's settle specifically for finding the "My NoteSelf" text which is in the AppBar.
    // If we want to wait for loading to complete, we might need to pump.

    // Instead of pumpAndSettle which times out if there's an indefinite animation (like CircularProgressIndicator),
    // we just pump a few frames to let the UI settle a bit.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify 'New Entry' button is present (it's in the FAB, so independent of body loading state)
    expect(find.text('New Entry'), findsOneWidget);
  });
}
