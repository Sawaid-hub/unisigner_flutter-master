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
  bool _notifications = true;
  bool _soundEffects = true;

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
    final userStats = appState.userStats;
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
          color: Colors.white,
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
            color: const Color(0xFFF8FAFC), // slate-50
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildContent(appState, userStats, profileData, messages),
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
    UserStats userStats,
    ProfileData profileData,
    List<Message> messages,
  ) {
    switch (_selectedView) {
      case 0:
        return _buildProfileView(appState, userStats, profileData);
      case 1:
        return _buildStatsView(userStats, messages);
      case 2:
        return _buildSettingsView(appState);
      default:
        return const SizedBox();
    }
  }

  Widget _buildProfileView(
    AppState appState,
    UserStats userStats,
    ProfileData profileData,
  ) {
    return Column(
      children: [
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.purple.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100, width: 2),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue.shade600,
                  child: Container(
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
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profileData.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profileData.email,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      appState.setCurrentScreen(Screen.editProfile);
                    },
                    icon: const Icon(
                      LucideIcons.user,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Edit Profile',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ).wrapWithGradient(const [
                  Color(0xFF2563EB),
                  Color(0xFF9333EA),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '${userStats.totalTranslations}',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.blue.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total Translations',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        '${userStats.minutesUsed}',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.purple.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Minutes Used',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsView(UserStats userStats, List<Message> messages) {
    return Column(
      children: [
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.barChart3,
                      size: 20,
                      color: Colors.blue.shade600,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Usage Overview',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${userStats.totalTranslations}',
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.blue.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Translations',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${userStats.minutesUsed}',
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.amber.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Minutes',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...messages
                    .take(5)
                    .map(
                      (msg) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  msg.translation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              Text(
                                '${msg.timestamp.month}/${msg.timestamp.day}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsView(AppState appState) {
    return Column(
      children: [
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.globe,
                      color: Colors.blue.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Language Settings',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Preferred Sign Language',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<SignLanguage>(
                      isExpanded: true,
                      value: appState.selectedLanguage,
                      items: SignLanguage.values
                          .map(
                            (l) => DropdownMenuItem(
                              value: l,
                              child: Text(l.name.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) appState.setSelectedLanguage(val);
                      },
                    ),
                  ),
                ),
              ],
            ),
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
                      LucideIcons.bell,
                      color: Colors.purple.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Notifications',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text(
                    'Push Notifications',
                    style: TextStyle(fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Receive daily reminders',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _notifications,
                  onChanged: (val) => setState(() => _notifications = val),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  title: const Text(
                    'Sound Effects',
                    style: TextStyle(fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Play sounds for actions',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _soundEffects,
                  onChanged: (val) => setState(() => _soundEffects = val),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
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
        icon: Icon(icon, size: 16, color: Colors.black54),
        label: Text(label, style: const TextStyle(color: Colors.black87)),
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
