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
  try {
    await initializeBackend();
  } on FormatException catch (error) {
    runApp(_BackendSetupRequiredApp(message: error.message));
    return;
  } catch (_) {
    runApp(
      const _BackendSetupRequiredApp(
        message: 'Could not initialize Supabase. Check your local backend settings and try again.',
      ),
    );
    return;
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository?>.value(
          value: AuthRepository(Supabase.instance.client),
        ),
        Provider<ProfileRepository?>.value(
          value: ProfileRepository(Supabase.instance.client),
        ),
        Provider<SavedPhraseStore?>.value(
          value: SavedPhraseRepository(Supabase.instance.client),
        ),
        Provider<SignCatalogStore?>.value(
          value: SignCatalogRepository(Supabase.instance.client),
        ),
        Provider<SignFavoriteStore?>.value(
          value: SignFavoriteRepository(Supabase.instance.client),
        ),
        Provider<UserPreferencesStore?>.value(
          value: UserPreferencesRepository(Supabase.instance.client),
        ),
        Provider<TranslationHistoryStore?>.value(
          value: TranslationHistoryRepository(Supabase.instance.client),
        ),
        ChangeNotifierProvider(
          create: (context) => AppState(
            authRepository: context.read<AuthRepository?>(),
            profileRepository: context.read<ProfileRepository?>(),
            signCatalogStore: context.read<SignCatalogStore?>(),
            signFavoriteStore: context.read<SignFavoriteStore?>(),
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

class _BackendSetupRequiredApp extends StatelessWidget {
  const _BackendSetupRequiredApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'UNISIGNER setup',
    home: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Supabase setup required', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Text(message),
                  const SizedBox(height: 16),
                  const SelectableText(r'.\scripts\run_local.ps1'),
                  const SizedBox(height: 8),
                  const Text('Start Docker Desktop first. For hosted Supabase, provide the project URL and publishable key as build-time settings.'),
                ],
              ),
            ),
          ),
        ),
      ),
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
