import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/features/auth/screens/login_screen.dart';

class SidebarMenu extends StatefulWidget {
  final Function(String)? onMenuItemSelected;

  const SidebarMenu({super.key, this.onMenuItemSelected});

  @override
  State<SidebarMenu> createState() => _SidebarMenuState();
}

class _SubMenuItem {
  final String title;
  final IconData icon;

  _SubMenuItem(this.title, this.icon);
}

class _MenuItem {
  final String title;
  final dynamic icon;
  final List<_SubMenuItem>? subItems;

  _MenuItem(this.title, this.icon, {this.subItems});
}

class _SidebarMenuState extends State<SidebarMenu> {
  bool _isSettingsExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildLogoSection(),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: _buildMenuItems(),
            ),
          ),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Center(
      child: Image.asset(
        "assets/images/global/logoTreanos.png",
        width: 100,
        height: 100,
      ),
    );
  }

  Widget _buildMenuItems() {
    final menuItems = [
      _MenuItem('Dashboard', Icons.dashboard_outlined),
      _MenuItem('Appointment', 'assets/icons/global/appointment.png'),
      _MenuItem('Patient', 'assets/icons/global/patient_icon.png'),
      _MenuItem('Medications', 'assets/icons/global/medication_icon.png'),
      _MenuItem('Settings', Icons.settings, subItems: [
        _SubMenuItem('Account Information', Icons.account_circle),
        _SubMenuItem('Users', Icons.people_alt),
        _SubMenuItem('Roles', Icons.admin_panel_settings),
        _SubMenuItem('Security & Privacy', Icons.security),
      ]),
    ];

    return Column(
      children: menuItems.map((item) {
        Widget leadingIcon;
        if (item.icon is String) {
          leadingIcon = Image.asset(
            item.icon,
            width: 22,
            height: 22,
            color: Colors.white,
          );
        } else {
          leadingIcon = Icon(
            item.icon,
            color: Colors.white,
            size: 22,
          );
        }

        return Column(
          children: [
            ListTile(
              minLeadingWidth: 20,
              leading: leadingIcon,
              title: Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              contentPadding: EdgeInsets.zero,
              horizontalTitleGap: 10,
              trailing: item.subItems != null
                  ? Icon(
                      _isSettingsExpanded && item.title == 'Settings'
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
              onTap: () {
                if (item.subItems == null) {
                  widget.onMenuItemSelected?.call(item.title);
                } else if (item.title == 'Settings') {
                  setState(() {
                    _isSettingsExpanded = !_isSettingsExpanded;
                  });
                }
              },
            ),
            if (item.subItems != null &&
                item.title == 'Settings' &&
                _isSettingsExpanded)
              ...item.subItems!.map((subItem) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.only(left: 32),
                  child: ListTile(
                    minLeadingWidth: 20,
                    leading: Icon(
                      subItem.icon,
                      color: Colors.white, // Gardé en blanc pour consistance
                      size: 18,
                    ),
                    title: Text(
                      subItem.title,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 13,
                      ),
                    ),
                    contentPadding: EdgeInsets.zero,
                    horizontalTitleGap: 10,
                    onTap: () => widget.onMenuItemSelected?.call(subItem.title),
                  ),
                );
              }).toList(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildLogoutButton() {
    return ListTile(
      minLeadingWidth: 20,
      leading: const Icon(
        Icons.logout_outlined,
        color: AppColors.buttonPrimaryText,
        size: 22,
      ),
      title: const Text(
        'Log out',
        style: TextStyle(
          color: AppColors.textWhite,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      },
    );
  }
}
