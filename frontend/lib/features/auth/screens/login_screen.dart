import 'package:flutter/material.dart';
import 'package:frontend/features/auth/widgets/auth_card.dart';
import 'package:frontend/features/dashboard/screens/dashbaord_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F9FD),
      body: Stack(
        children: [
          // Cercles décoratifs

          // Carte de login centrée
          Center(
            child: SingleChildScrollView(
              child: AuthCard(
                onLoginSuccess: (user) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => DashboardScreen(user: user)),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
