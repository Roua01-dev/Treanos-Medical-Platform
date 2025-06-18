// lib/features/auth/widgets/role_row.dart - Version compacte et améliorée
import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/shared/widgets/buttons/icon_button.dart';

class RoleRow extends StatelessWidget {
  const RoleRow({
    super.key,
    required this.role,
    required this.showEditButton,
    required this.showDeleteButton,
    required this.onEditPressed,
    required this.onDeletePressed,
    required this.onPermissionChanged,
  });

  final Map<String, dynamic> role;
  final bool showEditButton;
  final bool showDeleteButton;
  final VoidCallback onEditPressed;
  final VoidCallback onDeletePressed;
  final Function(String, bool) onPermissionChanged;

  @override
  Widget build(BuildContext context) {
    final permissions = List<String>.from(role['permissions'] ?? []);
    final users = List<String>.from(role['users'] ?? []);
    final grouped = _groupPermissions(permissions);

    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ROLE NAME - Plus compact
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Color(0xFF1a1a1a),
                  ),
                ),
                const SizedBox(height: 4),
                // ✅ Badge compact pour le nombre d'utilisateurs
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: users.isEmpty
                        ? Colors.grey[100]
                        : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${users.length} ${users.length == 1 ? 'user' : 'users'}',
                    style: TextStyle(
                      fontSize: 10,
                      color:
                          users.isEmpty ? Colors.grey[600] : AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // PERMISSIONS - Version compacte avec clics fonctionnels
          Expanded(
            flex: 5,
            child: grouped.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'No permissions',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: grouped.entries.take(3).map((e) {
                      // ✅ Limiter à 3 groupes max
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.key.replaceAll('_', ' ').toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4C9FD7),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 3,
                              runSpacing: 2,
                              children: e.value.take(4).map((perm) {
                                // ✅ Limiter à 4 permissions par groupe
                                final selected = permissions.contains(perm);
                                final actionName =
                                    perm.split('_')[0].toUpperCase();

                                return GestureDetector(
                                  onTap: showEditButton
                                      ? () =>
                                          onPermissionChanged(perm, !selected)
                                      : null,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.primary.withOpacity(0.1)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.primary.withOpacity(0.3)
                                            : Colors.grey[300]!,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: Text(
                                      actionName,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w500,
                                        color: selected
                                            ? AppColors.primary
                                            : Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            // ✅ Afficher "+X more" s'il y a plus de permissions
                            if (e.value.length > 4)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '+${e.value.length - 4} more',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          // ASSIGNED USERS - Version compacte
          Expanded(
            flex: 3,
            child: users.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'No users assigned',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ Afficher les 2 premiers utilisateurs seulement
                      ...users.take(2).map((user) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Text(
                              user,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2a2a2a),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }).toList(),
                      // ✅ Afficher "+X more" s'il y a plus de 2 utilisateurs
                      if (users.length > 2)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue[25],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Text(
                            '+${users.length - 2} more',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),

          // ACTIONS - Version compacte
          SizedBox(
            width: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showEditButton)
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    onPressed: onEditPressed,
                    tooltip: 'Edit role',
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                if (showDeleteButton)
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: _canDeleteRole(role['name'])
                          ? Colors.red[400]
                          : Colors.grey[400],
                      size: 18,
                    ),
                    onPressed:
                        _canDeleteRole(role['name']) ? onDeletePressed : null,
                    tooltip: _canDeleteRole(role['name'])
                        ? 'Delete role'
                        : 'Cannot delete system role',
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _canDeleteRole(String roleName) {
    // Empêcher la suppression des rôles système
    const systemRoles = [
      'Admin',
      'Doctor',
      'Secretary',
      'User',
      'Nurse',
      'Receptionist'
    ];
    return !systemRoles.contains(roleName);
  }

  Map<String, List<String>> _groupPermissions(List<String> perms) {
    final map = <String, List<String>>{};
    for (final p in perms) {
      final parts = p.split('_');
      if (parts.length >= 2) {
        final entity = parts.length > 2 ? parts.sublist(1).join('_') : parts[1];
        map.putIfAbsent(entity, () => []).add(p);
      } else {
        // Si pas d'underscore, mettre dans "general"
        map.putIfAbsent('general', () => []).add(p);
      }
    }
    return map;
  }
}
