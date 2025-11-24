import 'package:flutter/material.dart';
import '../models/meal_details.dart';
import '../services/api_service.dart';
import '../widgets/details_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class MealDetailScreen extends StatefulWidget {
  static const routeName = '/meal-detail';
  final MealDetail? meal;
  final String? mealId;

  const MealDetailScreen({super.key, this.meal, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService api = ApiService();
  MealDetail? meal;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.meal != null) {
      meal = widget.meal;
      loading = false;
    } else if (widget.mealId != null) {
      loadMeal();
    }
  }

  void loadMeal() async {
    if (widget.mealId == null) return;
    meal = await api.getMealDetail(widget.mealId!);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(meal?.name ?? "Loading..."),
        backgroundColor: Colors.teal,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(meal!.image),
            ),

            const SizedBox(height: 16),


            Text(
              meal!.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),


            const Text(
              "Ingredients",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),


            ...meal!.ingredients.entries.map(
                  (e) => IngredientItem(
                ingredient: e.key,
                measure: e.value,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Instructions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              meal!.instructions,
              style: const TextStyle(
                fontSize: 16,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),


            if (meal!.youtube.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 20),
                  ),
                  onPressed: () {
                    launchUrl(Uri.parse(meal!.youtube));
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    "Watch on YouTube",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
