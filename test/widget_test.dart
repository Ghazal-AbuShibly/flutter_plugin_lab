import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_plugin_lab/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App displays all plugin sections', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Flutter Plugins Lab'), findsOneWidget);
    expect(find.text('URL Launcher'), findsOneWidget);
    expect(find.text('Shared Preferences'), findsOneWidget);
    expect(find.text('Image Picker'), findsOneWidget);
  });

  testWidgets('Save and load data successfully', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(
      find.byType(TextField),
      'Ghazal Abu Shibly',
    );

    await tester.ensureVisible(find.text('Save Data'));
    await tester.tap(find.text('Save Data'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Load Data'));
    await tester.tap(find.text('Load Data'));
    await tester.pumpAndSettle();

    expect(
      find.text('Stored Value: Ghazal Abu Shibly'),
      findsOneWidget,
    );
  });

  testWidgets('Load data when storage is empty', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Load Data'));
    await tester.tap(find.text('Load Data'));
    await tester.pumpAndSettle();

    expect(find.text('Stored Value: No Data'), findsOneWidget);
  });

  testWidgets('Show error when URL launch fails', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Simulate failure'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Flutter Website'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('Could not open the website. Please try again.'),
      findsOneWidget,
    );
  });
}