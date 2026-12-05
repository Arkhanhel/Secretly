// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Настройки расшифровки голосовых (29.11.2026): язык, скрывать мат,
/// автоматически расшифровывать входящие, точность, пробные расшифровки.
///
/// Хранятся на устройстве (не в профиле): модель и её размер — свойство
/// телефона. Читаются синхронно после [load]; до него — значения по
/// умолчанию.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Когда расшифровывать входящие голосовые сами, без нажатия.
enum VoiceAutoTranscribe { off, wifi, always }

/// Сколько расшифровок в неделю без Premium (как пробные у Telegram).
/// `0` — без пробных, только Premium. Действует, только когда монетизация
/// включена сервером: иначе расшифровка и так открыта всем.
const int kVoiceTxFreePerWeek = 2;

class VoiceTranscriptionPrefs extends ChangeNotifier {
  VoiceTranscriptionPrefs._();
  static final VoiceTranscriptionPrefs instance = VoiceTranscriptionPrefs._();

  static const String _kLanguage = 'voice_tx_language_v1';
  static const String _kHideProfanity = 'voice_tx_hide_profanity_v1';
  static const String _kAuto = 'voice_tx_auto_v1';
  static const String _kAccurate = 'voice_tx_accurate_v1';
  static const String _kFreeWeek = 'voice_tx_free_week_v1';
  static const String _kFreeUsed = 'voice_tx_free_used_v1';
  static const String _kWhisperLoading = 'voice_tx_whisper_loading_v1';
  static const String _kWhisperBroken = 'voice_tx_whisper_broken_v1';

  bool _loaded = false;
  String _language = 'auto';
  bool _hideProfanity = false;
  VoiceAutoTranscribe _auto = VoiceAutoTranscribe.off;
  bool _accurate = true;
  String _freeWeek = '';
  int _freeUsed = 0;
  Set<String> _whisperBroken = <String>{};

  /// `auto` — по языку приложения и телефона; иначе код ISO-639-1.
  String get language => _language;
  bool get hideProfanity => _hideProfanity;
  VoiceAutoTranscribe get auto => _auto;

  /// Точнее (модель small) или быстрее (base). Только для расшифровки
  /// Whisper; распознавание Apple на iPhone от этого не зависит.
  bool get accurate => _accurate;

  Future<void> load() async {
    if (_loaded) return;
    try {
      final p = await SharedPreferences.getInstance();
      _language = p.getString(_kLanguage) ?? 'auto';
      _hideProfanity = p.getBool(_kHideProfanity) ?? false;
      _auto = VoiceAutoTranscribe.values.firstWhere(
        (v) => v.name == p.getString(_kAuto),
        orElse: () => VoiceAutoTranscribe.off,
      );
      _accurate = p.getBool(_kAccurate) ?? true;
      _freeWeek = p.getString(_kFreeWeek) ?? '';
      _freeUsed = p.getInt(_kFreeUsed) ?? 0;
      _whisperBroken = (p.getStringList(_kWhisperBroken) ?? const <String>[])
          .toSet();
      // Загрузка модели не дошла до конца — приложение упало на ней.
      final loading = p.getString(_kWhisperLoading);
      if (loading != null && loading.isNotEmpty) {
        _whisperBroken.add(loading);
        await p.setStringList(_kWhisperBroken, _whisperBroken.toList());
        await p.remove(_kWhisperLoading);
      }
      _loaded = true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save(void Function(SharedPreferences p) write) async {
    notifyListeners();
    try {
      write(await SharedPreferences.getInstance());
    } catch (_) {}
  }

  Future<void> setLanguage(String v) {
    _language = v.trim().isEmpty ? 'auto' : v.trim().toLowerCase();
    return _save((p) => p.setString(_kLanguage, _language));
  }

  Future<void> setHideProfanity(bool v) {
    _hideProfanity = v;
    return _save((p) => p.setBool(_kHideProfanity, v));
  }

  Future<void> setAuto(VoiceAutoTranscribe v) {
    _auto = v;
    return _save((p) => p.setString(_kAuto, v.name));
  }

  Future<void> setAccurate(bool v) {
    _accurate = v;
    return _save((p) => p.setBool(_kAccurate, v));
  }

  /// Модель Whisper уронила приложение на этом телефоне — больше не грузим.
  bool whisperBroken(String model) => _whisperBroken.contains(model);

  Future<void> markWhisperLoading(String model) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kWhisperLoading, model);
    } catch (_) {}
  }

  Future<void> markWhisperLoaded() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_kWhisperLoading);
    } catch (_) {}
  }

  /// Неделя для пробных: «год-неделя» по понедельникам, по местному времени.
  @visibleForTesting
  static String weekKey(DateTime now) {
    final d = DateTime(now.year, now.month, now.day);
    final monday = d.subtract(Duration(days: d.weekday - 1));
    return '${monday.year}-${monday.month}-${monday.day}';
  }

  /// Сколько пробных осталось на этой неделе.
  int freeLeft([DateTime? now]) {
    final wk = weekKey(now ?? DateTime.now());
    final used = wk == _freeWeek ? _freeUsed : 0;
    return (kVoiceTxFreePerWeek - used).clamp(0, kVoiceTxFreePerWeek);
  }

  /// Потратить одну пробную. `false` — пробных нет.
  Future<bool> takeFree([DateTime? now]) async {
    if (freeLeft(now) <= 0) return false;
    final wk = weekKey(now ?? DateTime.now());
    if (wk != _freeWeek) {
      _freeWeek = wk;
      _freeUsed = 0;
    }
    _freeUsed += 1;
    await _save((p) {
      p.setString(_kFreeWeek, _freeWeek);
      p.setInt(_kFreeUsed, _freeUsed);
    });
    return true;
  }

  @visibleForTesting
  void debugReset() {
    _loaded = false;
    _language = 'auto';
    _hideProfanity = false;
    _auto = VoiceAutoTranscribe.off;
    _accurate = true;
    _freeWeek = '';
    _freeUsed = 0;
    _whisperBroken = <String>{};
  }
}
