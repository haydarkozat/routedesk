import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:routedesk/main.dart';
import 'package:routedesk/providers/app_state.dart';

void main() {
  testWidgets('App launches and shows RouteDesk title', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const RouteDeskApp(),
      ),
    );
    await tester.pump();
    // App should start in dark mode showing RouteDesk branding
    expect(find.text('RouteDesk'), findsOneWidget);
  });

  testWidgets('Bottom navigation has correct tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const RouteDeskApp(),
      ),
    );
    await tester.pump();

    // PRD specifies 5 bottom nav tabs
    expect(find.text('Sefer'), findsOneWidget);
    expect(find.text('Evraklar'), findsOneWidget);
    expect(find.text('Araç'), findsOneWidget);
    expect(find.text('Sürücü'), findsOneWidget);
    expect(find.text('Mesajlar'), findsOneWidget);
  });

  testWidgets('AppState initializes with mock trip data', (WidgetTester tester) async {
    final appState = AppState();
    expect(appState.currentTrip, isNotNull);
    expect(appState.currentTrip!.destination, equals('Hamburg Limanı'));
    expect(appState.documents.length, greaterThan(0));
    expect(appState.isDarkMode, isTrue);
    appState.dispose();
  });

  testWidgets('Dark mode toggle works', (WidgetTester tester) async {
    final appState = AppState();
    expect(appState.isDarkMode, isTrue);
    appState.toggleDarkMode();
    expect(appState.isDarkMode, isFalse);
    appState.toggleDarkMode();
    expect(appState.isDarkMode, isTrue);
    appState.dispose();
  });

  testWidgets('Drive session has valid initial values', (WidgetTester tester) async {
    final appState = AppState();
    final session = appState.driveSession;
    expect(session.continuousDriveMinutes, greaterThan(0));
    expect(session.dailyDriveMinutes, greaterThan(0));
    expect(session.driveScore, inInclusiveRange(0, 100));
    appState.dispose();
  });
}
