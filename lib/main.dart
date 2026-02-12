import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'firebase_options.dart';
import ' core/ theme/app_theme.dart';
import ' screens/auth/welcome_screen.dart';
import ' screens/auth/login_screen.dart';
import ' screens/auth/signup_screen.dart';
import ' screens/auth/profile/complete_profile_screen.dart';
import 'main_wrapper.dart'; // This contains your BottomNavBar

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Check if user is logged in
  User? user = FirebaseAuth.instance.currentUser;
  String initialRoute = user != null ? '/home' : '/';

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: LevaraFitApp(initialRoute: initialRoute),
    ),
  );
}

class LevaraFitApp extends StatelessWidget {
  final String initialRoute;
  const LevaraFitApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LevaraFit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/complete_profile': (context) => const CompleteProfileScreen(),
        '/home': (context) => MainWrapper(), // The hub for Home, AI, Progress, etc.
      },
    );
  }
}