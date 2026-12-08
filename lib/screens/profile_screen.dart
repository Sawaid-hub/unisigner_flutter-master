import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../providers/app_state.dart';
import '../models/types.dart';
import '../backend/auth_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedView = 0; // 0: Profile, 1: Stats, 2: Settings

  Future<void> _handleAccountAction() async {
    final auth = context.read<AuthRepository?>();
    if (auth?.currentUser == null) {
      context.read<AppState>().setCurrentScreen(Screen.account);
      return;
    }

    try {
      await auth!.signOut();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('You are signed out.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profileData = appState.profileData;
    final messages = appState.messages;

    return Column(
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2563EB),
                Color(0xFF9333EA),
              ], // blue-600 to purple-600
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Manage your account & settings',
                style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 12),
              ),
            ],
          ),
        ),

        // Tab Navigation
        Container(
          color: Theme.of(context).colorScheme.surface,
          child: Row(
            children: [
              _buildTab(0, 'Profile'),
              _buildTab(1, 'Statistics'),
              _buildTab(2, 'Settings'),
            ],
          ),
        ),

        // Content
        Expanded(
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildContent(appState, profileData, messages),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTab(int index, String title) {
    final isSelected = _selectedView == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedView = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.blue.shade600 : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.blue.shade600 : Colors.grey.shade500,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    AppState appState,
    ProfileData profileData,
    List<Message> messages,
  ) {
    switch (_selectedView) {
      case 0:
        return _buildProfileView(appState, profileData);
      case 1:
        return _buildStatsView(appState, messages);
      case 2:
        return _buildSettingsView(appState);
      default:
        return const SizedBox();
    }
  }

  Widget _buildProfileView(AppState appState, ProfileData profileData) {
    final signedIn = context.read<AuthRepository?>()?.currentUser != null;
    return Column(
      children: [
        Card(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                  Theme.of(context).colorScheme.surface,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue.shade600,
                  backgroundImage: profileData.avatarUrl == null
                      ? null
                      : NetworkImage(profileData.avatarUrl!),
                  child: profileData.avatarUrl == null
                      ? Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFFA855F7)],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              profileData.initials,
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  profileData.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (profileData.email.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    profileData.email,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => appState.setCurrentScreen(
                      signedIn ? Screen.editProfile : Screen.account,
                    ),
                    icon: Icon(signedIn ? LucideIcons.user : Icons.login, color: Colors.white, size: 16),
                    label: Text(
                      signedIn ? 'Edit Profile' : 'Sign in or create an account',
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ).wrapWithGradient(const [Color(0xFF2563EB), Color(0xFF9333EA)]),
              ],
            ),
          ),
        ),
        if (signedIn) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _activityCard(
                  'Saved phrases',
                  '${appState.savedPhrases.length}',
                  Colors.blue.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _activityCard(
                  'Saved history',
                  appState.saveTranslationHistory ? '${appState.messages.length}' : 'Off',
                  Colors.purple.shade600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStatsView(AppState appState, List<Message> messages) {
    final signedIn = context.read<AuthRepository?>()?.currentUser != null;
    if (!signedIn) {
      return Center(
        child: TextButton(
          onPressed: () => appState.setCurrentScreen(Screen.account),
          child: const Text('Sign in to view your account activity'),
        ),
      );
    }
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: _activityCard('Saved phrases', '${appState.savedPhrases.length}', Colors.blue.shade600)),
                const SizedBox(width: 12),
                Expanded(child: _activityCard('Saved history', appState.saveTranslationHistory ? '${messages.length}' : 'Off', Colors.purple.shade600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recent saved history', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (!appState.saveTranslationHistory)
                  const Text('Translation history is off in Privacy settings.')
                else if (messages.isEmpty)
                  const Text('No saved translations yet.')
                else
                  ...messages.take(5).map((message) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(message.translation),
                    subtitle: Text(message.timestamp.toLocal().toString()),
                  )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _activityCard(String label, String value, Color valueColor) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, color: valueColor, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    ),
  );

  Widget _buildSettingsView(AppState appState) {
    return Column(
      children: [
        Card(
          child: const ListTile(
            leading: Icon(Icons.language),
            title: Text('Sign language'),
            subtitle: Text('Pakistan Sign Language (PSL)'),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.moon,
                      color: Colors.indigo.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Appearance',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(fontSize: 14),
                  ),
                  value: appState.darkMode,
                  onChanged: (val) => appState.setDarkMode(val),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsButton(
          LucideIcons.shield,
          'Privacy & Security',
          () => appState.setCurrentScreen(Screen.privacySecurity),
        ),
        const SizedBox(height: 8),
        _buildSettingsButton(
          LucideIcons.user,
          'Account',
          () => appState.setCurrentScreen(Screen.account),
        ),
        const SizedBox(height: 8),
        _buildSettingsButton(
          LucideIcons.helpCircle,
          'Help & Support',
          () => appState.setCurrentScreen(Screen.helpSupport),
        ),
        const SizedBox(height: 8),
        _buildSettingsButton(
          LucideIcons.info,
          'About Unisigner',
          () => appState.setCurrentScreen(Screen.about),
        ),
        const SizedBox(height: 16),
        _buildAccountActionButton(),
      ],
    );
  }

  Widget _buildAccountActionButton() {
    final auth = context.watch<AuthRepository?>();
    return StreamBuilder(
      stream: auth?.authStateChanges,
      builder: (context, snapshot) {
        final signedIn = auth?.currentUser != null;
        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _handleAccountAction,
            icon: Icon(
              signedIn ? LucideIcons.logOut : LucideIcons.logIn,
              color: signedIn ? Colors.red : Colors.blue,
            ),
            label: Text(
              signedIn ? 'Log Out' : 'Sign In or Create Account',
              style: TextStyle(color: signedIn ? Colors.red : Colors.blue),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: signedIn ? Colors.red : Colors.blue),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingsButton(IconData icon, String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        label: Text(
          label,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          side: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}

extension GradientButton on Widget {
  Widget wrapWithGradient(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(8),
      ),
      child: this,
    );
  }
}
