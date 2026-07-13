import 'package:flutter/material.dart';
import 'package:spinora/theme/fortune_trail_theme.dart';
import '../services/supabase_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _message;
  bool _isError = false;
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _message = 'Email and password are required.';
        _isError = true;
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _message = 'Password must be at least 6 characters.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
      _isError = false;
    });

    try {
      final response = _isLogin
          ? await SupabaseService.signInWithEmail(
              email: email,
              password: password,
            )
          : await SupabaseService.signUpWithEmail(
              email: email,
              password: password,
            );

      if (!_isLogin && response.session == null) {
        setState(() {
          _message =
              'Account created. Check your email to confirm it, then sign in.';
          _isError = false;
          _isLogin = true;
        });
        return;
      }

      await SupabaseService.createProfileIfNeeded();

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (error) {
      setState(() {
        _message = _friendlyAuthError(error);
        _isError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _friendlyAuthError(Object error) {
    final message = error.toString().replaceFirst(
      'AuthException(message: ',
      '',
    );
    if (message.contains('Invalid login credentials')) {
      return 'Those login details did not match an account.';
    }
    if (message.contains('Email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (message.contains('Supabase.instance')) {
      return 'Supabase is not initialized. Restart the app with the latest build.';
    }
    return message;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: FortuneTrailTheme.duskGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.casino,
                      size: 62,
                      color: FortuneTrailTheme.savannaGold,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Spinora',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: FortuneTrailTheme.savannaGold,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isLogin
                          ? 'Enter the lounge'
                          : 'Create your player account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FortuneTrailTheme.warmIvory.withValues(
                          alpha: 0.9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      decoration: BoxDecoration(
                        color: FortuneTrailTheme.deepCanopy.withValues(
                          alpha: 0.92,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: FortuneTrailTheme.savannaGold.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: FortuneTrailTheme.nearBlack.withValues(
                              alpha: 0.55,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: const Icon(Icons.email_outlined),
                                labelStyle: TextStyle(
                                  color: FortuneTrailTheme.warmIvory.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                filled: true,
                                fillColor: FortuneTrailTheme.nearBlack
                                    .withValues(alpha: 0.35),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FortuneTrailTheme.savannaGold
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _passwordController,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                labelStyle: TextStyle(
                                  color: FortuneTrailTheme.warmIvory.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                filled: true,
                                fillColor: FortuneTrailTheme.nearBlack
                                    .withValues(alpha: 0.35),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: FortuneTrailTheme.savannaGold
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              obscureText: true,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _isLoading ? null : _submit(),
                            ),
                            const SizedBox(height: 18),
                            if (_message != null) ...[
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: _isError
                                      ? const Color(0xFF3A1117)
                                      : const Color(0xFF14331F),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _isError
                                        ? const Color(0xFFE05A6A)
                                        : const Color(0xFF55C878),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(_message!),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FortuneTrailTheme.savannaGold,
                                foregroundColor: FortuneTrailTheme.nearBlack,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              onPressed: _isLoading ? null : _submit,
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.login),
                              label: Text(
                                _isLogin ? 'Sign In' : 'Sign Up',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => setState(() {
                                      _isLogin = !_isLogin;
                                      _message = null;
                                    }),
                              child: Text(
                                _isLogin
                                    ? 'Need an account? Sign up'
                                    : 'Already have an account? Sign in',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Social casino entertainment only. No cash prizes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFB9A98A)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
