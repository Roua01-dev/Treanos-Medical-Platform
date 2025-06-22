// lib/features/patient/widgets/patient_row_enhanced.dart - CORRIGÉ
import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/features/patient/models/patient.dart';
import 'package:intl/intl.dart';

class PatientRowEnhanced extends StatelessWidget {
  final Patient patient;
  final Function(String) onAction;

  const PatientRowEnhanced({
    super.key,
    required this.patient,
    required this.onAction,
  });

  String _getPatientStatus() {
    final now = DateTime.now();
    final daysSinceRegistration =
        now.difference(patient.dateOfRegistration ?? now).inDays;

    if (daysSinceRegistration < 7) return "New";
    if (daysSinceRegistration < 30) return "Active";
    if (daysSinceRegistration < 90) return "Follow-up";
    return "Inactive";
  }

  Color _statusColor(String status) {
    switch (status) {
      case "Active":
        return Colors.green;
      case "Follow-up":
        return Colors.orange;
      case "Inactive":
        return Colors.grey;
      case "New":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _getPatientStatus();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          // Patient Name + Age + Email
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${patient.age} years • ${patient.email}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Last Consultation
          Expanded(
            flex: 2,
            child: Text(
              patient.dateOfRegistration != null
                  ? DateFormat('dd/MM/yyyy').format(patient.dateOfRegistration!)
                  : 'N/A',
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // 👈 STATUS - ALIGNEMENT CORRIGÉ
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(radius: 5, backgroundColor: _statusColor(status)),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // 👈 ACTIONS - ESPACEMENT RÉDUIT
          Expanded(
            flex: 3, // 👈 Réduit de 5 à 3
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionIcon(Icons.visibility, AppColors.primary,
                    "view_profile", 'View Profile'),
                _buildActionIcon(Icons.event_note, Colors.green,
                    "new_consultation", 'New Consultation'),
                _buildActionIcon(Icons.list_alt, Colors.blue,
                    "view_consultations", 'View Consultations'),
                _buildActionIcon(
                    Icons.edit, AppColors.primary, "edit", 'Edit Patient'),
                _buildActionIcon(
                    Icons.delete, Colors.red, "delete", 'Delete Patient'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 👈 WIDGET HELPER POUR RÉDUIRE L'ESPACEMENT
  Widget _buildActionIcon(
      IconData icon, Color color, String action, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => onAction(action),
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(4), // 👈 Padding réduit
          child: Icon(
            icon,
            color: color,
            size: 18, // 👈 Taille légèrement réduite
          ),
        ),
      ),
    );
  }
}
