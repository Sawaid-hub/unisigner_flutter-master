import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../providers/app_state.dart';
import '../models/types.dart';

// --- ChangePasswordScreen ---
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        _buildHeader(context, appState, 'Change Password', 'Update your security credentials'),
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPasswordField('Current Password', _showCurrent, () => setState(() => _showCurrent = !_showCurrent)),
                          const SizedBox(height: 16),
                          _buildPasswordField('New Password', _showNew, () => setState(() => _showNew = !_showNew), helperText: 'Must be at least 8 characters'),
                          const SizedBox(height: 16),
                          _buildPasswordField('Confirm New Password', _showConfirm, () => setState(() => _showConfirm = !_showConfirm)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: Colors.blue.shade50,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Password Requirements:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('• At least 8 characters long\n• Contains uppercase and lowercase letters\n• Contains at least one number\n• Contains at least one special character',
                              style: TextStyle(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => appState.setCurrentScreen(Screen.profile),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA)]),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully!')));
                              appState.setCurrentScreen(Screen.profile);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Update Password', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(String label, bool show, VoidCallback onToggle, {String? helperText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          obscureText: !show,
          decoration: InputDecoration(
            hintText: 'Enter password',
            prefixIcon: const Icon(LucideIcons.lock, size: 20),
            suffixIcon: IconButton(
              icon: Icon(show ? LucideIcons.eyeOff : LucideIcons.eye, size: 20),
              onPressed: onToggle,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(helperText, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
      ],
    );
  }
}

// --- PrivacySecurityScreen ---
class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _twoFactor = false;
  bool _biometric = true;
  bool _saveHistory = true;
  bool _shareAnalytics = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        _buildHeader(context, appState, 'Privacy & Security', 'Manage your privacy settings'),
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.lock, color: Colors.blue.shade600, size: 20),
                              const SizedBox(width: 8),
                              const Text('Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            title: const Text('Two-Factor Authentication'),
                            subtitle: const Text('Add an extra layer of security', style: TextStyle(fontSize: 12)),
                            value: _twoFactor,
                            onChanged: (val) => setState(() => _twoFactor = val),
                            contentPadding: EdgeInsets.zero,
                          ),
                          const Divider(),
                          SwitchListTile(
                            title: const Text('Biometric Login'),
                            subtitle: const Text('Use fingerprint or face ID', style: TextStyle(fontSize: 12)),
                            value: _biometric,
                            onChanged: (val) => setState(() => _biometric = val),
                            contentPadding: EdgeInsets.zero,
                          ),
                          const Divider(),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => appState.setCurrentScreen(Screen.changePassword),
                              icon: const Icon(LucideIcons.shield, size: 16),
                              label: const Text('Change Password'),
                              style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft, padding: const EdgeInsets.all(16)),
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
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.eye, color: Colors.purple.shade600, size: 20),
                              const SizedBox(width: 8),
                              const Text('Privacy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            title: const Text('Save Translation History'),
                            subtitle: const Text('Keep record of your translations', style: TextStyle(fontSize: 12)),
                            value: _saveHistory,
                            onChanged: (val) => setState(() => _saveHistory = val),
                            contentPadding: EdgeInsets.zero,
                          ),
                          const Divider(),
                          SwitchListTile(
                            title: const Text('Share Analytics'),
                            subtitle: const Text('Help us improve the app', style: TextStyle(fontSize: 12)),
                            value: _shareAnalytics,
                            onChanged: (val) => setState(() => _shareAnalytics = val),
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
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.history, color: Colors.amber.shade600, size: 20),
                              const SizedBox(width: 8),
                              const Text('Data Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildFullWidthButton('Download My Data', Colors.black87),
                          const SizedBox(height: 8),
                          _buildFullWidthButton('Clear Translation History', Colors.red.shade600),
                          const SizedBox(height: 8),
                          _buildFullWidthButton('Delete My Account', Colors.red.shade600),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue.shade50,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.blue.shade200)),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('We take your privacy seriously. Read our Privacy Policy and Terms of Service for more information.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFullWidthButton(String label, Color color) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(16),
          foregroundColor: color,
        ),
        child: Text(label),
      ),
    );
  }
}

// --- HelpSupportScreen ---
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int? _expandedFaq;

  final _faqs = [
    {'q': 'How do I start translating sign language?', 'a': 'Go to the Translator tab, position your hands in front of the camera, and tap "Start Sign Detection".'},
    {'q': 'Which sign languages are supported?', 'a': 'Currently, we support Pakistani Sign Language (PSL).'},
    {'q': 'Does the translator recognize signs yet?', 'a': 'Not yet. The camera screen currently simulates results with sample words and does not analyze camera images.'},
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        _buildHeader(context, appState, 'Help & Support', "We're here to help you"),
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildQuickAction(LucideIcons.messageCircle, 'Live Chat', Colors.blue),
                      const SizedBox(width: 12),
                      _buildQuickAction(LucideIcons.mail, 'Email Us', Colors.purple),
                      const SizedBox(width: 12),
                      _buildQuickAction(LucideIcons.phone, 'Call Us', Colors.green),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.helpCircle, color: Colors.blue.shade600, size: 20),
                              const SizedBox(width: 8),
                              const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...List.generate(_faqs.length, (index) {
                            final isExpanded = _expandedFaq == index;
                            return Column(
                              children: [
                                ListTile(
                                  title: Text(_faqs[index]['q']!, style: const TextStyle(fontSize: 14)),
                                  trailing: Icon(isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 20),
                                  onTap: () => setState(() => _expandedFaq = isExpanded ? null : index),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                if (isExpanded)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(_faqs[index]['a']!, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                  ),
                                if (index < _faqs.length - 1) const Divider(),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.send, color: Colors.purple.shade600, size: 20),
                              const SizedBox(width: 8),
                              const Text('Send us a Message', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text('Your Message', style: TextStyle(fontSize: 14, color: Colors.grey)),
                          const SizedBox(height: 8),
                          TextField(
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Describe your issue...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA)]),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Icon(LucideIcons.send, color: Colors.white, size: 16),
                              label: const Text('Send Message', style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAction(IconData icon, String label, MaterialColor color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200, width: 2),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.shade100, shape: BoxShape.circle),
              child: Icon(icon, color: color.shade600),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}

// --- AboutScreen ---
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        _buildHeader(
          context,
          appState,
          'About Unisigner',
          'A Pakistani Sign Language app prototype',
        ),
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Card(
                    elevation: 1,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.blue.shade50, Colors.purple.shade50]),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade100, width: 2),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF9333EA)]),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Center(child: Icon(LucideIcons.sparkles, color: Colors.white, size: 40)),
                          ),
                          const SizedBox(height: 16),
                          const Text('Unisigner', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const Text('Version 1.0.0', style: TextStyle(color: Colors.grey)),
                          const Text(
                            'Sign Language Communication Prototype',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.heart, color: Colors.red.shade500, size: 20),
                              const SizedBox(width: 8),
                              const Text(
                                'About this project',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Unisigner is a Flutter prototype exploring tools that may support communication between Deaf and hearing people. It focuses on Pakistani Sign Language (PSL) and brings together a camera preview, a sample sign dictionary, saved phrases, and translation history.',
                            style: TextStyle(color: Colors.black54, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Key Features', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildFeatureItem(LucideIcons.camera, Colors.blue, 'Camera Preview', 'View the camera feed on a supported device'),
                          const SizedBox(height: 12),
                          _buildFeatureItem(LucideIcons.book, Colors.purple, 'PSL Sample Dictionary', 'Search example signs by word and category'),
                          const SizedBox(height: 12),
                          _buildFeatureItem(LucideIcons.messageSquare, Colors.green, 'Phrases and History', 'Favorite phrases and review translations in-session'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.amber.shade50,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.amber.shade200),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Prototype status',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Sign detection is simulated with sample words. The app does not analyze camera frames or recognize signs yet. Most profile, phrase, and translation data is not saved between app launches.',
                            style: TextStyle(color: Colors.black54, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'A work in progress exploring accessible communication tools.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, MaterialColor color, String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.shade100, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color.shade600, size: 16),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ],
    );
  }
}

// --- Shared Header Utility ---
Widget _buildHeader(BuildContext context, AppState appState, String title, String subtitle) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF2563EB), Color(0xFF9333EA)],
      ),
    ),
    child: Row(
      children: [
        IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => appState.setCurrentScreen(Screen.profile),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 12)),
          ],
        ),
      ],
    ),
  );
}
