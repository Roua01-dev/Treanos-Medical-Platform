import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';

class SidebarMenu extends StatelessWidget {
  const SidebarMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: AppColors.sidebarBackground,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLogoSection(),
          const SizedBox(height: 40),
          _buildMenuItems(),
          const Spacer(),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child:
              const Icon(Icons.medical_services, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TREANOS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'your digital doctor tool',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuItems() {
    final menuItems = [
      _MenuItem('Dashboard', Icons.dashboard_outlined),
      _MenuItem('Schedule', Icons.calendar_today_outlined),
      _MenuItem('Patient', Icons.people_outline),
      _MenuItem('Medications', Icons.medication_outlined),
      _MenuItem('Chat', Icons.chat_bubble_outline),
      _MenuItem('Settings', Icons.settings_outlined),
    ];

    return Column(
      children: menuItems.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            minLeadingWidth: 20,
            leading: Icon(
              item.icon,
              color: AppColors.sidebarIcon,
              size: 24,
            ),
            title: Text(
              item.title,
              style: const TextStyle(
                color: AppColors.sidebarText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: 12,
            onTap: () {},
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLogoutButton() {
    return ListTile(
      minLeadingWidth: 20,
      leading: const Icon(
        Icons.logout_outlined,
        color: AppColors.sidebarIcon,
        size: 24,
      ),
      title: const Text(
        'Log out',
        style: TextStyle(
          color: AppColors.sidebarText,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      contentPadding: EdgeInsets.zero,
      horizontalTitleGap: 12,
      onTap: () {},
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;

  _MenuItem(this.title, this.icon);
}
