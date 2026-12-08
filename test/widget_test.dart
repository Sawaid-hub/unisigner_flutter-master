import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unisigner_flutter/main.dart';
import 'package:unisigner_flutter/providers/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('onboarding can advance, skip, and open the home screen', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to UNISIGNER'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Learn & Practice'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(state.hasCompletedOnboarding, isTrue);
    expect(find.text('UNISIGNER'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('skip onboarding persists completion', (tester) async {
    final state = AppState();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('unisigner_onboarding_completed'), isTrue);
    expect(find.text('UNISIGNER'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}

Widget _app(AppState state) => ChangeNotifierProvider<AppState>.value(
  value: state,
  child: const UnisignerApp(),
);

