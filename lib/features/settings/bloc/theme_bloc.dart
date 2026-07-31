import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/services/local_storage_service.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ChangeThemeEvent extends ThemeEvent {
  final AppThemeMode mode;
  const ChangeThemeEvent(this.mode);
  @override
  List<Object?> get props => [mode];
}

class ChangeLocaleEvent extends ThemeEvent {
  final String languageCode;
  const ChangeLocaleEvent(this.languageCode);
  @override
  List<Object?> get props => [languageCode];
}

class ThemeState extends Equatable {
  final AppThemeMode themeMode;
  final Locale locale;

  const ThemeState({
    required this.themeMode,
    required this.locale,
  });

  @override
  List<Object?> get props => [themeMode, locale];
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final LocalStorageService _storage;

  ThemeBloc(this._storage)
      : super(ThemeState(
          themeMode: _storage.getThemeMode(),
          locale: Locale(_storage.getLocaleCode()),
        )) {
    on<ChangeThemeEvent>((event, emit) async {
      await _storage.setThemeMode(event.mode);
      emit(ThemeState(themeMode: event.mode, locale: state.locale));
    });

    on<ChangeLocaleEvent>((event, emit) async {
      await _storage.setLocaleCode(event.languageCode);
      emit(ThemeState(themeMode: state.themeMode, locale: Locale(event.languageCode)));
    });
  }
}
