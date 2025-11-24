import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_details.dart';

class ApiService {
  final String baseUrl = "https://www.themealdb.com/api/json/v1/1/";

  Future<List<Category>> getCategories() async {
    final res = await http.get(Uri.parse("${baseUrl}categories.php"));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List categoriesJson = data['categories'];
      return categoriesJson.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final res = await http.get(
      Uri.parse("${baseUrl}filter.php?c=$category"),
    );

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final List mealsJson = data['meals'];
      return mealsJson.map((json) => Meal.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    final res = await http.get(
      Uri.parse("${baseUrl}search.php?s=$query"),
    );

    if (res.statusCode == 200) {
      final data = json.decode(res.body);


      if (data["meals"] == null) return [];

      final List mealsJson = data['meals'];
      return mealsJson.map((json) => Meal.fromJson(json)).toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  Future<MealDetail> getMealDetail(String id) async {
    final res = await http.get(
      Uri.parse("${baseUrl}lookup.php?i=$id"),
    );

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return MealDetail.fromJson(data["meals"][0]);
    } else {
      throw Exception('Failed to load meal detail');
    }
  }
  Future<MealDetail> getRandomMeal() async {
    final res = await http.get(Uri.parse("${baseUrl}random.php"));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return MealDetail.fromJson(data["meals"][0]);
    } else {
      throw Exception('Failed to load random meal');
    }
  }

}
