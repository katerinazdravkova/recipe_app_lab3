import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_service.dart';

class FavoriteButton extends StatelessWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;
    return ListenableBuilder(
      listenable: favorites,
      builder: (_, __) {
        final selected = favorites.isFavorite(meal.id);
        return IconButton.filledTonal(
          icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
          color: Colors.red,
          tooltip: selected ? 'Отстрани од омилени' : 'Додај во омилени',
          onPressed: () => favorites.toggle(meal),
        );
      },
    );
  }
}
