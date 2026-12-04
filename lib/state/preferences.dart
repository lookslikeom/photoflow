import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/photo.dart';

class ThemePreference extends ValueNotifier<ThemeMode> {
  ThemePreference(this._preferences)
    : super(
        ThemeMode.values.firstWhere(
          (mode) => mode.name == _preferences.getString('theme'),
          orElse: () => ThemeMode.system,
        ),
      );

  final SharedPreferences _preferences;

  Future<void> select(ThemeMode mode) async {
    if (await _preferences.setString('theme', mode.name)) value = mode;
  }
}

class SavedPhotos extends ChangeNotifier {
  SavedPhotos(this._preferences, String uid) : _key = 'saved-photos:$uid' {
    for (final entry in _preferences.getStringList(_key) ?? <String>[]) {
      final photo = Photo.fromJson(jsonDecode(entry) as Map<String, dynamic>);
      _photos[photo.id] = photo;
    }
  }

  final SharedPreferences _preferences;
  final String _key;
  final _photos = <int, Photo>{};
  bool _writing = false;
  bool _disposed = false;

  List<Photo> get photos => _photos.values.toList().reversed.toList();
  bool contains(int id) => _photos.containsKey(id);

  Future<void> toggle(Photo photo) async {
    if (_writing) return;
    _writing = true;
    final previous = Map<int, Photo>.of(_photos);
    if (contains(photo.id)) {
      _photos.remove(photo.id);
    } else {
      _photos[photo.id] = photo;
    }
    notifyListeners();
    try {
      final entries = _photos.values
          .map((p) => jsonEncode(p.toJson()))
          .toList();
      if (!await _preferences.setStringList(_key, entries)) {
        throw StateError('Saved photos could not be written.');
      }
    } catch (_) {
      _photos
        ..clear()
        ..addAll(previous);
      if (!_disposed) notifyListeners();
      rethrow;
    } finally {
      _writing = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
