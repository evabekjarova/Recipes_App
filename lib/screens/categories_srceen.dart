import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_widget.dart';
import 'meal_screen_details.dart';
import '../screens/favourites_screen.dart';
import '../screens/profile.dart';


class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<Category> categories = [];
  List<Category> filtered = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void loadCategories() async {
    final data = await api.getCategories();
    setState(() {
      categories = data;
      filtered = data;
      loading = false;
    });
  }

  void filter(String query) {
    final q = query.toLowerCase();
    setState(() {
      filtered = categories
          .where((c) => c.name.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Categories"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: "Random Meal",
            onPressed: () async {
              final meal = await api.getRandomMeal();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MealDetailScreen(meal: meal),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
          IconButton(onPressed: () =>
              Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => ProfilePage())),
              icon: Icon(Icons.person_outline, color: Colors.red.shade700)
          )
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search categories...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: filter,
            ),
          ),


          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("No categories found"))
                : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return CategoryCard(category: filtered[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
