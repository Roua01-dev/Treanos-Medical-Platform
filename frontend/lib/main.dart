import 'package:flutter/material.dart';
import 'package:frontend/features/dashboard/screens/dashbaord_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Thème global avec fond blanc
      theme: ThemeData(
        scaffoldBackgroundColor:
            Colors.white, 
        primarySwatch: Colors.blue,
      ),

      // Écran principal direct vers le dashboard
      home: const DashboardScreen(),

      // Configuration des routes pour l'évolutivité
      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        // '/patients': (context) => const PatientScreen(),
      },
    );
  }
}
