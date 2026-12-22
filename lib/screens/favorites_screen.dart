import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: ListenableBuilder(
        listenable: FavoritesService.instance,
        builder: (_, __) {
          final meals = FavoritesService.instance.items;
          if (meals.isEmpty) {
            return const Center(child: Text('Сè уште немате омилени рецепти'));
          }
          return MealGrid(meals: meals);
        },
      ),
    );
  }
}
