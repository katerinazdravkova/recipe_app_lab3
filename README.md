# Рецепти – Лабораториска вежба 2

Flutter апликација која користи [TheMealDB API](https://www.themealdb.com/api.php).

## Функционалности
- Листа на категории (картичка: име, слика, опис) + пребарување
- Јадења по категорија (grid) + пребарување (`search.php?s=`, филтрирано по категорија)
- Детален рецепт: слика, име, состојки, инструкции, YouTube линк
- Рандом рецепт на денот (копче во AppBar)

## Структура
```
lib/
  main.dart
  models/    category.dart, meal.dart, meal_detail.dart
  services/  api_service.dart
  screens/   categories_screen.dart, meals_screen.dart, meal_detail_screen.dart
  widgets/   category_card.dart, meal_card.dart, search_field.dart, error_view.dart
```

## Стартување
```
flutter create recipe_app
# замени ја папката lib/ со оваа
flutter pub add http url_launcher
flutter run
```

### Android поставки (AndroidManifest.xml, во <manifest>)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<queries>
  <intent>
    <action android:name="android.intent.action.VIEW"/>
    <data android:scheme="https"/>
  </intent>
</queries>
```


## Лабораториска вежба 3

Омилени рецепти (shared_preferences), Firebase и дневна нотификација во 12:00.

### 1. Пакети
```
flutter pub add shared_preferences firebase_core firebase_messaging
flutter pub add flutter_local_notifications:^19.0.0 flutter_timezone:^4.1.0 timezone:^0.10.0
```

### 2. Firebase
```
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```
Изберете го вашиот Firebase проект и Android. Се генерира `lib/firebase_options.dart`.

### 3. android/app/src/main/AndroidManifest.xml
Пред `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```
Внатре во `<application>`:
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
    </intent-filter>
</receiver>
```

### 4. android/app/build.gradle.kts
```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true // додадете во постоечкиот блок
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

### 5. Тестирање
- Локална нотификација: привремено сменете `reminderHour`/`reminderMinute` на 2-3 минути од сега (може да доцни неколку минути).
- Push: копирајте го `FCM token` од конзолата на апликацијата, па во Firebase: Messaging > нова кампања > Send test message.

### Screenshots
Додадете ги во папката `screenshots/`.
