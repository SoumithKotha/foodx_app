import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'screen.dart'; // MainNav
import 'cart_provider.dart';

// ✅ (OPTIONAL) Import MapScreen if you want global navigation later
import 'map_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // ✅ Optional theme (looks better with maps)
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),

      // ✅ Auth flow remains same
      home: const AuthCheck(),

      // ✅ OPTIONAL: Global routes (VERY USEFUL)
      routes: {
        '/map': (context) => const MapScreen(),
      },
    );
  }
}

/// ================= AUTH CHECK =================

class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        /// ✅ Logged in → Main app
        if (snapshot.hasData) {
          return const MainNav();
        }

        /// ❌ Not logged in
        return const SignupScreen();
      },
    );
  }
}