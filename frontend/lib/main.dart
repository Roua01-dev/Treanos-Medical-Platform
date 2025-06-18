// lib/main.dart - Version mise à jour
import 'package:flutter/material.dart';
import 'package:frontend/features/auth/providers/role_provider.dart';
import 'package:provider/provider.dart';
import 'package:frontend/features/auth/providers/auth_provider.dart';
import 'package:frontend/features/auth/providers/user_provider.dart'; // Ajout du UserProvider
import 'package:frontend/features/auth/screens/login_screen.dart';
import 'package:frontend/features/dashboard/screens/dashbaord_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(
            create: (context) => RoleProvider()), // ✅ Ajouter ceci
        // ... autres providers
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.white,
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Vérifier l'état d'authentification au démarrage
        if (authProvider.status == AuthStatus.initial) {
          // Déclencher la vérification de l'état d'auth
          Future.microtask(() => authProvider.checkAuthStatus());

          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Rediriger selon l'état d'authentification
        if (authProvider.isAuthenticated && authProvider.user != null) {
          return DashboardScreen(user: authProvider.user!);
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
