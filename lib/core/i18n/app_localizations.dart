import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('es'), // Spanish
    Locale('fr'), // French
    Locale('de'), // German
    Locale('hi'), // Hindi
    Locale('zh'), // Chinese
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Task & Reminder Hub',
      'dashboard': 'Dashboard',
      'reminders': 'Reminders',
      'tasks': 'Tasks',
      'reports': 'Reports',
      'calendar': 'Calendar',
      'settings': 'Settings',
      'guest_mode': 'Guest Mode',
      'sign_in': 'Sign In',
      'sign_out': 'Sign Out',
      'sync_status': 'Sync Status',
      'total_reminders': 'Total Reminders',
      'completed_tasks': 'Completed Tasks',
      'overdue': 'Overdue',
      'streak': 'Day Streak',
      'priority': 'Priority',
      'due_date': 'Due Date',
      'progress': 'Progress',
      'categories': 'Categories',
      'save': 'Save',
      'cancel': 'Cancel',
      'create_reminder': 'Create Reminder',
      'create_task': 'Create Task',
      'share': 'Share',
      'theme': 'Theme',
      'language': 'Language',
    },
    'es': {
      'app_title': 'Recordatorios y Tareas',
      'dashboard': 'Panel',
      'reminders': 'Recordatorios',
      'tasks': 'Tareas',
      'reports': 'Informes',
      'calendar': 'Calendario',
      'settings': 'Ajustes',
      'guest_mode': 'Modo Invitado',
      'sign_in': 'Iniciar Sesión',
      'sign_out': 'Cerrar Sesión',
      'sync_status': 'Estado de Sincronización',
      'total_reminders': 'Total Recordatorios',
      'completed_tasks': 'Tareas Completadas',
      'overdue': 'Vencidos',
      'streak': 'Racha de Días',
      'priority': 'Prioridad',
      'due_date': 'Fecha de Vencimiento',
      'progress': 'Progreso',
      'categories': 'Categorías',
      'save': 'Guardar',
      'cancel': 'Cancelar',
      'create_reminder': 'Crear Recordatorio',
      'create_task': 'Crear Tarea',
      'share': 'Compartir',
      'theme': 'Tema',
      'language': 'Idioma',
    },
    'fr': {
      'app_title': 'Rappels et Tâches',
      'dashboard': 'Tableau de bord',
      'reminders': 'Rappels',
      'tasks': 'Tâches',
      'reports': 'Rapports',
      'calendar': 'Calendrier',
      'settings': 'Paramètres',
      'guest_mode': 'Mode Invité',
      'sign_in': 'Se connecter',
      'sign_out': 'Se déconnecter',
      'sync_status': 'Statut de sync',
      'total_reminders': 'Total rappels',
      'completed_tasks': 'Tâches terminées',
      'overdue': 'En retard',
      'streak': 'Série de jours',
      'priority': 'Priorité',
      'due_date': 'Date d\'échéance',
      'progress': 'Progression',
      'categories': 'Catégories',
      'save': 'Enregistrer',
      'cancel': 'Annuler',
      'create_reminder': 'Créer un rappel',
      'create_task': 'Créer une tâche',
      'share': 'Partager',
      'theme': 'Thème',
      'language': 'Langue',
    },
    'de': {
      'app_title': 'Erinnerungen & Aufgaben',
      'dashboard': 'Dashboard',
      'reminders': 'Erinnerungen',
      'tasks': 'Aufgaben',
      'reports': 'Berichte',
      'calendar': 'Kalender',
      'settings': 'Einstellungen',
      'guest_mode': 'Gastmodus',
      'sign_in': 'Anmelden',
      'sign_out': 'Abmelden',
      'sync_status': 'Sync-Status',
      'total_reminders': 'Gesamte Erinnerungen',
      'completed_tasks': 'Erledigte Aufgaben',
      'overdue': 'Überfällig',
      'streak': 'Tages-Streak',
      'priority': 'Priorität',
      'due_date': 'Fälligkeitsdatum',
      'progress': 'Fortschritt',
      'categories': 'Kategorien',
      'save': 'Speichern',
      'cancel': 'Abbrechen',
      'create_reminder': 'Erinnerung erstellen',
      'create_task': 'Aufgabe erstellen',
      'share': 'Teilen',
      'theme': 'Design',
      'language': 'Sprache',
    },
    'hi': {
      'app_title': 'स्मरण और कार्य',
      'dashboard': 'डैशबोर्ड',
      'reminders': 'रिमाइंडर',
      'tasks': 'कार्य',
      'reports': 'रिपोर्ट',
      'calendar': 'कैलेंडर',
      'settings': 'सेटिंग्स',
      'guest_mode': 'अतिथि मोड',
      'sign_in': 'साइन इन करें',
      'sign_out': 'साइन आउट',
      'sync_status': 'सिंक स्थिति',
      'total_reminders': 'कुल रिमाइंडर',
      'completed_tasks': 'पूरे कार्य',
      'overdue': 'अतिदेय',
      'streak': 'निरंतरता दिन',
      'priority': 'प्राथमिकता',
      'due_date': 'अंतिम तिथि',
      'progress': 'प्रगति',
      'categories': 'श्रेणियाँ',
      'save': 'सहेजें',
      'cancel': 'रद्द करें',
      'create_reminder': 'रिमाइंडर बनाएं',
      'create_task': 'कार्य बनाएं',
      'share': 'शेयर करें',
      'theme': 'थीम',
      'language': 'भाषा',
    },
    'zh': {
      'app_title': '提醒与任务中心',
      'dashboard': '仪表板',
      'reminders': '提醒',
      'tasks': '任务',
      'reports': '报告',
      'calendar': '日历',
      'settings': '设置',
      'guest_mode': '游客模式',
      'sign_in': '登录',
      'sign_out': '退出登录',
      'sync_status': '同步状态',
      'total_reminders': '提醒总数',
      'completed_tasks': '已完成任务',
      'overdue': '已逾期',
      'streak': '连续打卡天数',
      'priority': '优先级',
      'due_date': '截止日期',
      'progress': '进度',
      'categories': '分类',
      'save': '保存',
      'cancel': '取消',
      'create_reminder': '创建提醒',
      'create_task': '创建任务',
      'share': '分享',
      'theme': '主题',
      'language': '语言',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es', 'fr', 'de', 'hi', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
