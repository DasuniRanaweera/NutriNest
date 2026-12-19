
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'providers/app_provider.dart';

// ------------------------------------------
// MAIN FUNCTION
// ------------------------------------------

Future<void> main() async {

  // Initialize Flutter.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Start the NutriNest application.
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: const NutriNestApp(),
    ),
  );
}

// ------------------------------------------
// NUTRINEST APPLICATION
// ------------------------------------------

class NutriNestApp extends StatelessWidget {

  const NutriNestApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      // Application name.
      title: 'NutriNest',

      // Hide debug banner.
      debugShowCheckedModeBanner: false,

      // Premium Botanical theme.
      theme: AppTheme.lightTheme,

      // Material UI localization.
      localizationsDelegates:
      GlobalMaterialLocalizations.delegates,

      // Supported application language.
      supportedLocales: const [
        Locale('en'),
      ],

      // First screen.
      home: const SplashScreen(),
    );
  }
}
