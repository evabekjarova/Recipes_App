import 'package:flutter/material.dart';
import 'screens/categories_srceen.dart';
import 'screens/meal_screen.dart';
import 'screens/meal_screen_details.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes App',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),


      home: const CategoriesScreen(),
      routes: {
        MealsScreen.routeName: (ctx) => const MealsScreen(categoryName: ''),
        MealDetailScreen.routeName: (ctx) => const MealDetailScreen(mealId: ''),
      },
    );
  }
}
