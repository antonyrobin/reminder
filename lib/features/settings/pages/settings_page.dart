import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/theme_bloc.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../../reminder/bloc/reminder_bloc.dart';
import '../../reminder/bloc/reminder_event.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/widgets/glass_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeBloc = context.watch<ThemeBloc>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings & Configuration', style: theme.textTheme.headlineMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Profile Card
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is Authenticated) {
                final user = authState.user;
                return GlassCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          user.displayName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.displayName, style: theme.textTheme.titleLarge?.copyWith(fontSize: 18)),
                            const SizedBox(height: 2),
                            Text(user.email, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: user.isAnonymous
                                    ? Colors.orange.withValues(alpha: 0.2)
                                    : Colors.green.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                user.isAnonymous ? 'Guest Mode (Offline Only)' : 'Firebase Account (Synced)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: user.isAnonymous ? Colors.orange : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                        tooltip: 'Sign Out',
                        onPressed: () {
                          context.read<AuthBloc>().add(AuthSignOutRequested());
                        },
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox();
            },
          ),
          const SizedBox(height: 16),

          // Theme Selection
          Text('App Appearance & Theme', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          GlassCard(
            child: Column(
              children: AppThemeMode.values.map((mode) {
                return RadioListTile<AppThemeMode>(
                  value: mode,
                  groupValue: themeBloc.state.themeMode,
                  title: Text(mode.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    mode == AppThemeMode.specialNeon
                        ? 'Cyberpunk Midnight Neon with glowing glass effects'
                        : '${mode.name.toUpperCase()} mode',
                    style: const TextStyle(fontSize: 12),
                  ),
                  activeColor: theme.colorScheme.primary,
                  onChanged: (val) {
                    if (val != null) {
                      context.read<ThemeBloc>().add(ChangeThemeEvent(val));
                    }
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Language / i18n
          Text('Language & Locale (i18n)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          GlassCard(
            child: ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Language Selection'),
              trailing: DropdownButton<String>(
                value: themeBloc.state.locale.languageCode,
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English 🇺🇸')),
                  DropdownMenuItem(value: 'es', child: Text('Spanish 🇪🇸')),
                  DropdownMenuItem(value: 'fr', child: Text('French 🇫🇷')),
                  DropdownMenuItem(value: 'de', child: Text('German 🇩🇪')),
                  DropdownMenuItem(value: 'hi', child: Text('Hindi 🇮🇳')),
                  DropdownMenuItem(value: 'zh', child: Text('Chinese 🇨🇳')),
                ],
                onChanged: (code) {
                  if (code != null) {
                    context.read<ThemeBloc>().add(ChangeLocaleEvent(code));
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Firebase Data & Sync
          Text('Firebase Sync & Database', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: const Text('Manual Cloud Sync'),
                  subtitle: const Text('Trigger immediate offline-to-online delta sync'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      context.read<ReminderBloc>().add(TriggerSyncEvent());
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Firebase cloud sync triggered!')),
                      );
                    },
                    child: const Text('Sync Now'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
