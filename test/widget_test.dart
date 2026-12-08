import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unisigner_flutter/main.dart';
import 'package:unisigner_flutter/backend/auth_repository.dart';
import 'package:unisigner_flutter/models/types.dart';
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
    state.dispose();
  });

  testWidgets('navigation destination selects the matching screen', (
    tester,
  ) async {
    final state = await _readyState();
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));

    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    navigation.onDestinationSelected?.call(2);
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.currentScreen, Screen.dictionary);
    expect(find.text('Search signs...'), findsOneWidget);

    final updatedNavigation = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    updatedNavigation.onDestinationSelected?.call(0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.currentScreen, Screen.home);
    expect(find.text('Start Translation'), findsOneWidget);
    state.dispose();
  });

  testWidgets('dictionary search filters the sample sign list', (tester) async {
    final state = await _readyState(screen: Screen.dictionary);
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.enterText(find.byType(TextField).first, 'Help');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Help').last, findsOneWidget);
    expect(find.text('Hello'), findsNothing);
    state.dispose();
  });

  testWidgets('profile edits update the displayed profile', (tester) async {
    final state = await _readyState(screen: Screen.profile);
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Edit Profile'));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.enterText(find.byType(TextField).at(0), 'Ada Lovelace');
    await tester.enterText(find.byType(TextField).at(1), 'ada@example.com');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pump();
    await tester.tap(find.text('Save Changes'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(state.profileData.name, 'Ada Lovelace');
    expect(state.profileData.email, 'ada@example.com');
    expect(state.profileData.initials, 'AL');
    expect(find.text('Ada Lovelace'), findsOneWidget);
    state.dispose();
  });

  testWidgets('profile theme switch changes app theme', (tester) async {
    final state = await _readyState(screen: Screen.profile);
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Settings').last);
    await tester.pump(const Duration(milliseconds: 500));

    expect(state.darkMode, isFalse);
    await tester.ensureVisible(find.text('Dark Mode'));
    await tester.pump();
    await tester.tap(find.text('Dark Mode'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.darkMode, isTrue);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    state.dispose();
  });

  testWidgets('guest profile exposes a working sign-in route', (tester) async {
    final state = await _readyState(screen: Screen.profile);
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Sign in or create an account'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(state.currentScreen, Screen.account);
    expect(
      find.textContaining('Supabase is not configured.'),
      findsOneWidget,
    );
    state.dispose();
  });

  testWidgets('profile picture control is interactive', (tester) async {
    final state = await _readyState(screen: Screen.editProfile);
    await tester.pumpWidget(_app(state));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Change profile picture'), findsOneWidget);
    await tester.tap(find.text('Change profile picture'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
    state.dispose();
  });

  testWidgets('all declared screens build without framework exceptions', (
    tester,
  ) async {
    final state = await _readyState();
    await tester.pumpWidget(_app(state));

    const screens = <Screen, String>{
      Screen.home: 'UNISIGNER',
      Screen.translator: 'Translator',
      Screen.dictionary: 'Search signs...',
      Screen.profile: 'Manage your account & settings',
      Screen.account: 'Account',
      Screen.editProfile: 'Update your information',
      Screen.changePassword: 'Update your security credentials',
      Screen.privacySecurity: 'Manage your privacy settings',
      Screen.helpSupport: 'Help & Support',
      Screen.about: 'About Unisigner',
    };

    for (final entry in screens.entries) {
      state.setCurrentScreen(entry.key);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.text(entry.value),
        findsOneWidget,
        reason: 'Screen ${entry.key} should render',
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'Screen ${entry.key} should not throw',
      );
    }
    state.dispose();
  });
}

Widget _app(AppState state) => Provider<AuthRepository?>.value(
  value: null,
  child: ChangeNotifierProvider<AppState>.value(
    value: state,
    child: Provider<ProfileRepository?>.value(
      value: null,
      child: const UnisignerApp(),
    ),
  ),
);

Future<AppState> _readyState({Screen screen = Screen.home}) async {
  final state = AppState();
  await state.completeOnboarding();
  state.setCurrentScreen(screen);
  return state;
}
