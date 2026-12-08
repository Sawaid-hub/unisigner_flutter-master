import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../providers/app_state.dart';
import '../models/types.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    int currentIndex = 0;
    switch (appState.currentScreen) {
      case Screen.home:
        currentIndex = 0;
        break;
      case Screen.translator:
        currentIndex = 1;
        break;
      case Screen.dictionary:
        currentIndex = 2;
        break;
      case Screen.profile:
      case Screen.account:
      case Screen.editProfile:
      case Screen.changePassword:
      case Screen.privacySecurity:
      case Screen.helpSupport:
      case Screen.about:
        currentIndex = 3;
        break;
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        Screen nextScreen;
        switch (index) {
          case 0:
            nextScreen = Screen.home;
            break;
          case 1:
            nextScreen = Screen.translator;
            break;
          case 2:
            nextScreen = Screen.dictionary;
            break;
          case 3:
            nextScreen = Screen.profile;
            break;
          default:
            nextScreen = Screen.home;
        }
        appState.setCurrentScreen(nextScreen);
      },
      destinations: const [
        NavigationDestination(icon: Icon(LucideIcons.home), label: 'Home'),
        NavigationDestination(
          icon: Icon(LucideIcons.camera),
          label: 'Translate',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.book),
          label: 'Dictionary',
        ),
        NavigationDestination(icon: Icon(LucideIcons.user), label: 'Profile'),
      ],
    );
  }
}
