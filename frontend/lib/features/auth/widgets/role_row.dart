import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/shared/widgets/buttons/icon_button.dart';

class RoleRow extends StatelessWidget {
  const RoleRow({
    super.key,
    required this.role,
    required this.onEditPressed,
    required this.onDeletePressed,
    required this.onPermissionChanged,
  });

  final Map<String, dynamic> role;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;
  final Function(String, bool) onPermissionChanged;

  @override
  Widget build(BuildContext context) {
    final grouped = _groupPermissions(role['permissions'] as List<String>);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ROLE NAME
          Expanded(
            flex: 2,
            child: Text(
              role['name'] as String,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          // PERMISSIONS
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: grouped.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.key.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4C9FD7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: e.value.map((perm) {
                          final selected = (role['permissions'] as List<String>)
                              .contains(perm);
                          return FilterChip(
                            label: Text(perm.split('_')[0]),
                            selected: selected,
                            onSelected: (s) =>
                                onPermissionChanged(perm, !selected),
                            selectedColor: AppColors.primary.withOpacity(.2),
                            checkmarkColor: AppColors.primary,
                            labelStyle: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // USERS
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: (role['users'] as List<String>).map((u) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(u, style: const TextStyle(fontSize: 14)),
                );
              }).toList(),
            ),
          ),

          // ACTIONS
          SizedBox(
            width: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppIconButton(
                  icon: Icons.edit,
                    onPressed: onEditPressed,
                    iconColor: AppColors.primary),
                AppIconButton(
                  icon: Icons.delete,
                  iconColor: const Color.fromARGB(255, 225, 42, 42),
                  onPressed: onDeletePressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<String>> _groupPermissions(List<String> perms) {
    final map = <String, List<String>>{};
    for (final p in perms) {
      final parts = p.split('_');
      if (parts.length == 2) {
        map.putIfAbsent(parts[1], () => []).add(p);
      }
    }
    return map;
  }
}
