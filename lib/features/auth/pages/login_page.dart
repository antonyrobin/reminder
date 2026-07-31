import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../core/widgets/glass_card.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onEmailSubmit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            AuthSignInWithEmail(
              _emailController.text.trim(),
              _passwordController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo & Branding
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.notifications_active_rounded, size: 44, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text('Task & Reminder Hub', style: theme.textTheme.headlineLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Offline-First Mobile & Web Tracker with Firebase Sync',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),

                  GlassCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) =>
                                (val == null || !val.contains('@')) ? 'Enter a valid email' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) =>
                                (val == null || val.length < 6) ? 'Password must be 6+ chars' : null,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _onEmailSubmit,
                            child: const Text('Sign In with Email', style: TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('OR CONTINUE WITH'),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Google Sign-In
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 28, color: Colors.red),
                    label: const Text('Sign In with Google', style: TextStyle(fontSize: 15)),
                    onPressed: () {
                      context.read<AuthBloc>().add(AuthSignInWithGoogle());
                    },
                  ),
                  const SizedBox(height: 10),

                  // Apple Sign-In
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    icon: const Icon(Icons.apple_rounded, size: 24, color: Colors.white),
                    label: const Text('Sign In with Apple', style: TextStyle(fontSize: 15)),
                    onPressed: () {
                      context.read<AuthBloc>().add(AuthSignInWithApple());
                    },
                  ),
                  const SizedBox(height: 16),

                  // Guest / Anonymous Mode
                  TextButton.icon(
                    icon: const Icon(Icons.person_outline_rounded),
                    label: const Text('Explore as Guest (Offline Mode)', style: TextStyle(fontSize: 14)),
                    onPressed: () {
                      context.read<AuthBloc>().add(AuthSignInAsGuest());
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
