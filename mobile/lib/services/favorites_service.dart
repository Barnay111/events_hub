import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';

/// Избранное без аккаунта: снимки событий хранятся на устройстве,
/// поэтому список открывается и без сети, и после того, как событие пропало из ленты.
class FavoritesService extends ChangeNotifier {
  static final FavoritesService instance = FavoritesService._internal();
  factory FavoritesService() => instance;
  FavoritesService._internal();

  static const String _storageKey = 'favorite_events_v1';

  final List<EventItem> _events = [];
  SharedPreferences? _prefs;

  /// Сначала самые недавно добавленные.
  List<EventItem> get events => List.unmodifiable(_events);

  int get count => _events.length;

  bool isFavorite(String eventId) => _events.any((e) => e.id == eventId);

  Future<void> load() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_storageKey);
      _events.clear();
      if (raw != null) {
        final list = json.decode(raw) as List<dynamic>;
        _events.addAll(list
            .whereType<Map>()
            .map((m) => EventItem.fromJson(Map<String, dynamic>.from(m)))
            .where((e) => e.id.isNotEmpty));
      }
    } catch (e) {
      // повреждённые данные не должны ронять приложение — начинаем с пустого списка
      debugPrint('FavoritesService.load failed: $e');
      _events.clear();
    }
    notifyListeners();
  }

  Future<void> toggle(EventItem event) =>
      isFavorite(event.id) ? remove(event.id) : add(event);

  Future<void> add(EventItem event) async {
    if (event.id.isEmpty || isFavorite(event.id)) return;
    _events.insert(0, event);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String eventId) async {
    final before = _events.length;
    _events.removeWhere((e) => e.id == eventId);
    if (_events.length == before) return;
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setString(_storageKey, json.encode(_events.map((e) => e.toJson()).toList()));
    } catch (e) {
      debugPrint('FavoritesService.save failed: $e');
    }
  }

  @visibleForTesting
  void resetForTest() {
    _events.clear();
    _prefs = null;
  }
}
