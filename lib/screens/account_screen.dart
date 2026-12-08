import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../backend/auth_repository.dart';
import '../models/types.dart';
import '../providers/app_state.dart';

/// Sign-in and account creation screen. Backend calls are unavailable in demo
/// mode, which is shown plainly instead of pretending that a login succeeded.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _creatingAccount = false;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthRepository auth) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });

    try {
      final response = _creatingAccount
          ? await auth.signUp(
              email: _emailController.text,
              password: _passwordController.text,
              displayName: _nameController.text,
            )
          : await auth.signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      final user = response.user;
      if (user == null || response.session == null) {
        setState(
          () => _notice =
              'Check your email for the confirmation link, then sign in.',
        );
      } else {
        await context.read<AppState>().refreshProfile();
        if (!mounted) return;
        context.read<AppState>().setCurrentScreen(Screen.profile);
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReset(AuthRepository auth) async {
    try {
      AuthInput.validateEmail(_emailController.text);
      await auth.sendPasswordReset(_emailController.text);
      if (mounted) {
        setState(() {
          _error = null;
          _notice = 'If this email has an account, a reset link has been sent.';
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    }
  }

  Future<void> _signOut(AuthRepository auth) async {
    setState(() => _busy = true);
    try {
      await auth.signOut();
      if (mounted) setState(() => _notice = 'You are signed out.');
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(Object error) {
    if (error is FormatException) return error.message;
    if (error is AuthException) return error.message;
    return 'The account request failed. Check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final auth = context.watch<AuthRepository?>();
    final user = auth?.currentUser;

    return Column(
      children: [
        Container(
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
                onPressed: () => appState.setCurrentScreen(Screen.profile),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Text(
                'Account',
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (auth == null)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Account features are unavailable in demo mode. Configure the Supabase project settings to sign in or create an account.',
                    ),
                  ),
                )
              else if (user != null) ...[
                Text(
                  'Signed in as ${user.email ?? 'your account'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _busy ? null : () => _signOut(auth),
                  child: Text(_busy ? 'Please wait…' : 'Sign out'),
                ),
              ] else ...[
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Sign in')),
                    ButtonSegment(value: true, label: Text('Create account')),
                  ],
                  selected: {_creatingAccount},
                  onSelectionChanged: _busy
                      ? null
                      : (selection) => setState(() {
                          _creatingAccount = selection.first;
                          _error = null;
                          _notice = null;
                        }),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_creatingAccount) ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name (optional)',
                          ),
                          maxLength: 80,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          try {
                            AuthInput.validateEmail(value ?? '');
                            return null;
                          } on FormatException catch (error) {
                            return error.message;
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        obscureText: true,
                        validator: (value) {
                          try {
                            AuthInput.validatePassword(value ?? '');
                            return null;
                          } on FormatException catch (error) {
                            return error.message;
                          }
                        },
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                      if (_notice != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _notice!,
                          style: const TextStyle(color: Colors.green),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy ? null : () => _submit(auth),
                          child: Text(
                            _busy
                                ? 'Please wait…'
                                : _creatingAccount
                                ? 'Create account'
                                : 'Sign in',
                          ),
                        ),
                      ),
                      if (!_creatingAccount)
                        TextButton(
                          onPressed: _busy ? null : () => _sendReset(auth),
                          child: const Text('Forgot password?'),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
