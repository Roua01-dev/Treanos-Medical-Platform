import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? iconColor;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      color: iconColor,
      onPressed: onPressed,
    );
  }
}
