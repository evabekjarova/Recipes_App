import '../models/meal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesService {
  static final List<Meal> _favorites = [];


  static const String _prefsKey = 'favorite_meals';


  static Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_prefsKey);

    if (data != null) {
      final List decoded = jsonDecode(data);
      _favorites.clear();
      _favorites.addAll(decoded.map((m) => Meal.fromJson(m)).toList());
    }
  }

  static Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((m) => m.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    await _saveToPrefs();
  }

  static bool isFavorite(String mealId) {
    return _favorites.any((m) => m.id == mealId);
  }

  static List<Meal> getFavorites() {
    return _favorites;
  }


  static Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String data =
    jsonEncode(_favorites.map((m) => m.toJson()).toList());
    await prefs.setString(_prefsKey, data);
  }
}
