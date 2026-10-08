import 'package:commune/api/firebase_api.dart';
import 'package:commune/res/theme/app_theme.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _signOutOnFreshInstall();
  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

/// iOS keeps the Firebase Auth session in the Keychain, which survives deleting
/// and reinstalling the app, so a "fresh" install would still be logged in.
/// SharedPreferences is wiped with the app, so a missing flag means the app was
/// just (re)installed: start signed out.
Future<void> _signOutOnFreshInstall() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('installed_before') ?? false) return;
    await FirebaseAuth.instance.signOut();
    await prefs.setBool('installed_before', true);
  } catch (e) {
    debugPrint('Fresh-install check failed: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Commune',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Dark theme is wired but off: flip to ThemeMode.system when ready.
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child,
      ),
    );
  }
}
