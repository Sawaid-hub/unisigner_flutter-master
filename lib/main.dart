import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'backend/backend_bootstrap.dart';
import 'backend/auth_repository.dart';
import 'backend/sign_catalog_repository.dart';
import 'backend/saved_phrase_repository.dart';
import 'backend/translation_repository.dart';
import 'providers/app_state.dart';
import 'models/types.dart';
import 'widgets/bottom_nav.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/translator_screen.dart';
import 'screens/dictionary_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/sub_screens.dart';
import 'screens/account_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backendReady = await initializeBackend();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository?>.value(
          value: backendReady ? AuthRepository(Supabase.instance.client) : null,
        ),
        Provider<ProfileRepository?>.value(
          value: backendReady
              ? ProfileRepository(Supabase.instance.client)
              : null,
        ),
        Provider<SavedPhraseStore?>.value(
          value: backendReady
              ? SavedPhraseRepository(Supabase.instance.client)
              : null,
        ),
        Provider<SignCatalogStore?>.value(
          value: backendReady
              ? SignCatalogRepository(Supabase.instance.client)
              : null,
        ),
        Provider<UserPreferencesStore?>.value(
          value: backendReady
              ? UserPreferencesRepository(Supabase.instance.client)
              : null,
        ),
        Provider<TranslationHistoryStore?>.value(
          value: backendReady
              ? TranslationHistoryRepository(Supabase.instance.client)
              : null,
        ),
        ChangeNotifierProvider(
          create: (context) => AppState(
            authRepository: context.read<AuthRepository?>(),
            profileRepository: context.read<ProfileRepository?>(),
            signCatalogStore: context.read<SignCatalogStore?>(),
            savedPhraseStore: context.read<SavedPhraseStore?>(),
            userPreferencesStore: context.read<UserPreferencesStore?>(),
            translationHistoryStore: context.read<TranslationHistoryStore?>(),
          ),
        ),
      ],
      child: const UnisignerApp(),
    ),
  );
}

class UnisignerApp extends StatelessWidget {
  const UnisignerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          title: 'UNISIGNER',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              primary: Colors.blue.shade600,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.grey.shade50,
          ),
          darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
          ),
          themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const AppContainer(),
        );
      },
    );
  }
}

class AppContainer extends StatelessWidget {
  const AppContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (!appState.hasCompletedOnboarding) {
      return const OnboardingScreen();
    }

    Widget currentScreenWidget;
    switch (appState.currentScreen) {
      case Screen.home:
        currentScreenWidget = const HomeScreen();
        break;
      case Screen.translator:
        currentScreenWidget = const TranslatorScreen();
        break;
      case Screen.dictionary:
        currentScreenWidget = const DictionaryScreen();
        break;
      case Screen.profile:
        currentScreenWidget = const ProfileScreen();
        break;
      case Screen.account:
        currentScreenWidget = const AccountScreen();
        break;
      case Screen.editProfile:
        currentScreenWidget = const EditProfileScreen();
        break;
      case Screen.changePassword:
        currentScreenWidget = const ChangePasswordScreen();
        break;
      case Screen.privacySecurity:
        currentScreenWidget = const PrivacySecurityScreen();
        break;
      case Screen.helpSupport:
        currentScreenWidget = const HelpSupportScreen();
        break;
      case Screen.about:
        currentScreenWidget = const AboutScreen();
        break;
    }

    // Hide bottom nav on subscreens like edit profile, etc.
    final showBottomNav = [
      Screen.home,
      Screen.translator,
      Screen.dictionary,
      Screen.profile,
    ].contains(appState.currentScreen);

    return Scaffold(
      body: SafeArea(child: currentScreenWidget),
      bottomNavigationBar: showBottomNav ? const BottomNav() : null,
    );
  }
}
