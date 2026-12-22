import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

/// Омилени рецепти, зачувани локално на уредот.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final instance = FavoritesService._();
  static const _key = 'favorites';

  final Map<String, Meal> _items = {};

  List<Meal> get items => _items.values.toList();
  bool isFavorite(String id) => _items.containsKey(id);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    for (final s in prefs.getStringList(_key) ?? <String>[]) {
      final meal = Meal.fromJson(json.decode(s) as Map<String, dynamic>);
      _items[meal.id] = meal;
    }
    notifyListeners();
  }

  Future<void> toggle(Meal meal) async {
    if (_items.remove(meal.id) == null) _items[meal.id] = meal;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, _items.values.map((m) => json.encode(m.toJson())).toList());
  }
}
