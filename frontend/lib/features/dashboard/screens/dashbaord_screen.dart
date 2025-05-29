import 'package:flutter/material.dart';
import 'package:frontend/features/dashboard/widgets/sidebar_menu.dart';
import 'package:frontend/features/dashboard/widgets/top_app_bar.dart';
import 'package:frontend/features/dashboard/widgets/dashboard_content.dart'; // <-- N'oublie pas d'importer

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const SidebarMenu(),
          Expanded(
            child: Column(
              children: [
                const TopAppBar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: DashboardContent(), // <-- Intégration ici
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
