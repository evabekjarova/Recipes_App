import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../widgets/meal_widget.dart';
import '../screens/meal_screen_details.dart';
import '../services/api_service.dart';

class MealsScreen extends StatefulWidget {
  static const routeName = '/meals';
  final String categoryName;

  const MealsScreen({required this.categoryName, super.key});

  @override
  _MealsScreenState createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService api = ApiService();
  List<Meal> meals = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  void fetchMeals() async {
    setState(() => isLoading = true);
    try {
      final result = await api.getMealsByCategory(widget.categoryName);
      setState(() {
        meals = result;
      });
    } catch (e) {
      print('Error fetching meals: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void searchMeals(String query) async {
    setState(() => isLoading = true);
    try {
      final result =
      await api.searchMeals(query);
      setState(() {
        meals = result;
      });
    } catch (e) {
      print('Error searching meals: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search meals',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => searchMeals(searchController.text),
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: searchMeals,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 3 / 4,
              ),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];
                return MealGridItem(
                  meal: meal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MealDetailScreen(mealId: meal.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
