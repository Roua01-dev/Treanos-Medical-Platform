// lib/main.dart - FIXED VERSION WITH PRESCRIPTION PROVIDER
import 'package:flutter/material.dart';
import 'package:frontend/features/auth/providers/role_provider.dart';
import 'package:frontend/features/patient/providers/patient_provider.dart';
import 'package:frontend/features/consultation/providers/consultation_provider.dart';
import 'package:frontend/features/prescription/providers/prescription_provider.dart'; // 🆕 CORRECT IMPORT
import 'package:frontend/features/prescription/providers/medication_provider.dart';
import 'package:provider/provider.dart';
import 'package:frontend/features/auth/providers/auth_provider.dart';
import 'package:frontend/features/auth/providers/user_provider.dart';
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
        // Auth Providers
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => RoleProvider()),

        // Feature Providers
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => ConsultationProvider()),
        ChangeNotifierProvider(
            create: (_) => PrescriptionProvider()), // 🆕 FIXED
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TREANOS - Digital Doctor Tool',
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.white,
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Roboto',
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
