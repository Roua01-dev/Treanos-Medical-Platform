import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';

class PatientRow extends StatelessWidget {
  final String id, name, age, diagnosis, nextAppointment, status;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PatientRow({
    super.key,
    required this.id,
    required this.name,
    required this.age,
    required this.diagnosis,
    required this.nextAppointment,
    required this.status,
    required this.onEdit,
    required this.onDelete,
  });

  Color _statusColor(String status) {
    switch (status) {
      case "Urgent":
        return Colors.red;
      case "In Consultation":
        return Colors.blueAccent;
      case "Completed":
        return Colors.green;
      case "Waiting":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(id)),
          Expanded(child: Text(name)),
          Expanded(child: Text(age)),
          Expanded(child: Text(diagnosis)),
          Expanded(child: Text(nextAppointment)),
          Expanded(
            child: Row(
              children: [
                CircleAvatar(radius: 5, backgroundColor: _statusColor(status)),
                const SizedBox(width: 5),
                Text(status),
              ],
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color:AppColors.primary),
                  onPressed: onEdit,
                  tooltip: "Edit",
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Color.fromARGB(255, 225, 42, 42),
                  ),
                  onPressed: onDelete,
                  tooltip: "Delete",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
