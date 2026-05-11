import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner_app/app.dart';
import 'package:travel_planner_app/core/services/shared_preferences_service.dart';
import 'package:travel_planner_app/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load SharedPreferences before the widget tree so theme/locale are
  // available synchronously on first build.
  final prefs = await SharedPreferences.getInstance();

  // Initialize Firebase using the FlutterFire CLI-generated options.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ProviderScope(
      overrides: [
        // Inject the eagerly loaded SharedPreferences instance.
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const TravelPlannerApp(),
    ),
  );
}
