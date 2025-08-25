import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'locall_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(LocaleInitial());

  Future<void> loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString('locale') ?? 'ar';
      print('Loaded locale: $savedLocale'); // إضافة سجل للتحقق
      emit(LocaleChanged(Locale(savedLocale)));
    } catch (e) {
      emit(LocaleError(e.toString()));
    }
  }

  Future<void> changeLocale(String localeCode) async {
    try {
      final newLocale = Locale(localeCode);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('locale', localeCode);
      print('Saved locale: $localeCode'); // إضافة سجل للتحقق
      emit(LocaleChanged(newLocale));
    } catch (e) {
      emit(LocaleError(e.toString()));
    }
  }
}