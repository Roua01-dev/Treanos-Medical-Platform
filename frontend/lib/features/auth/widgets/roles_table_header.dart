import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';

class RolesTableHeader extends StatelessWidget {
  const RolesTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          // ROLE NAME
          Expanded(
            flex: 2,
            child: Text(
              'ROLE NAME',
              style: _headerStyle,
            ),
          ),
          // PERMISSIONS
          Expanded(
            flex: 6,
            child: Text(
              'PERMISSIONS',
              style: _headerStyle,
            ),
          ),
          // ASSIGNED USERS
          Expanded(
            flex: 2,
            child: Text(
              'ASSIGNED USERS',
              style: _headerStyle,
            ),
          ),
          // ACTIONS
          SizedBox(width: 80),
        ],
      ),
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textWhite,
  );
}
