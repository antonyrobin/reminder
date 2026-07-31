import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/firebase_sync_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/i18n/app_localizations.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/reminder/bloc/reminder_bloc.dart';
import 'features/reminder/bloc/reminder_event.dart';
import 'features/settings/bloc/theme_bloc.dart';

import 'features/auth/pages/login_page.dart';
import 'features/reminder/pages/reminder_list_page.dart';
import 'features/task/pages/task_list_page.dart';
import 'features/dashboard/pages/dashboard_page.dart';
import 'features/reports/pages/reports_page.dart';
import 'features/calendar/pages/calendar_page.dart';
import 'features/settings/pages/settings_page.dart';

class ReminderApp extends StatelessWidget {
  final LocalStorageService localStorageService;
  final FirebaseSyncService firebaseSyncService;
  final NotificationService notificationService;

  const ReminderApp({
    super.key,
    required this.localStorageService,
    required this.firebaseSyncService,
    required this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (_) => ThemeBloc(localStorageService),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(localStorageService, firebaseSyncService)
            ..add(AuthCheckRequested()),
        ),
        BlocProvider<ReminderBloc>(
          create: (_) => ReminderBloc(
            localStorageService,
            firebaseSyncService,
            notificationService,
          )..add(LoadRemindersEvent()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Task & Reminder Hub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(themeState.themeMode),
            locale: themeState.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AppMainShell(),
          );
        },
      ),
    );
  }
}

class AppMainShell extends StatefulWidget {
  const AppMainShell({super.key});

  @override
  State<AppMainShell> createState() => _AppMainShellState();
}

class _AppMainShellState extends State<AppMainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    ReminderListPage(),
    TaskListPage(),
    DashboardPage(),
    CalendarPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is AuthInitial || authState is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authState is Unauthenticated) {
          return const LoginPage();
        }

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (idx) => setState(() => _currentIndex = idx),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_active_rounded),
                label: 'Reminders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.task_alt_rounded),
                label: 'Tasks',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_rounded),
                label: 'Calendar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Reports',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
