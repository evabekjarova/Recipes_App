import 'package:flutter/material.dart';

class IngredientItem extends StatelessWidget {
  final String ingredient;
  final String measure;

  const IngredientItem({
    super.key,
    required this.ingredient,
    required this.measure,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check, size: 18, color: Colors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "$ingredient - $measure",
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
