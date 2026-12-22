import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // се генерира со: flutterfire configure
import 'screens/categories_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  await FavoritesService.instance.load();
  runApp(const RecipeApp());

  try {
    await NotificationService.init(_openRandomRecipe);
  } catch (e) {
    debugPrint('Нотификациите не се иницијализирани: $e');
  }
}

void _openRandomRecipe() {
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => const MealDetailScreen(isRandom: true)),
  );
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const CategoriesScreen(),
    );
  }
}
