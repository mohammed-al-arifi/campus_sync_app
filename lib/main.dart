import 'package:campus_sync_app/providers/courses_provider.dart';
import 'package:campus_sync_app/providers/event_provider.dart';
import 'package:campus_sync_app/providers/theme_provider.dart';
import 'package:campus_sync_app/screens/splash_screen.dart';
import 'package:flutter/material.dart'; 
import 'package:provider/provider.dart';//وعليكم السلام ورحمة الله وبركاته
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';

// import 'screens/login_screen.dart';
// import 'screens/student_dashboard.dart';
// import 'screens/admin_dashboard.dart';

Future<void> main() async {//
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options:
        DefaultFirebaseOptions
            .currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create:
              (_) => CourseProvider(),
        ),
        ChangeNotifierProvider(
          create:
              (_) => EventProvider(),
        ),
      ],
      child: CampusSyncApp(),
    ),
  );
}

class CampusSyncApp
    extends StatelessWidget {
  const CampusSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CampusSync',
          themeMode: themeProvider.themeMode,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: Colors.blue,
                  brightness: Brightness.light,
                ),
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: Colors.blue,
                  brightness: Brightness.dark,
                ),
          ),
          home: SplashScreen(),
        );
      },
    );
  }
}
