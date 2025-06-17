import 'package:flutter/material.dart';
import 'package:frontend/core/constants/add_button.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/features/patient/widgets/patient_row.dart';
import 'package:frontend/features/patient/widgets/table_header.dart';
import 'package:frontend/shared/widgets/buttons/icon_button.dart';

class PatientManagementPage extends StatelessWidget {
  final VoidCallback onAddPatientPressed;

  const PatientManagementPage({super.key, required this.onAddPatientPressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:
            const Text('Patients List', style: TextStyle(color: Colors.black)),
        actions: [
          AppIconButton(
            icon: Icons.filter_list,
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AddButton(
              text: 'Add Patient',
              onPressed: onAddPatientPressed,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            children: [
              // Header stylé
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                child: const Row(
                  children: [
                    TableHeader("Patient ID", color: Colors.white),
                    TableHeader("Patient", color: Colors.white),
                    TableHeader("Date of Birth", color: Colors.white),
                    TableHeader("Diagnosis", color: Colors.white),
                    TableHeader("Next Appointment", color: Colors.white),
                    TableHeader("Status", color: Colors.white),
                    TableHeader("Actions", color: Colors.white),
                  ],
                ),
              ),

              const Divider(height: 1, thickness: 1),

              // Liste scrollable
              Expanded(
                child: ListView.builder(
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return PatientRow(
                      id: "DO01$index",
                      name: "Patient $index",
                      age: "${25 + index} years old",
                      diagnosis: "Diagnosis $index",
                      nextAppointment: "04/${index + 10}/2025",
                      status: index % 4 == 0
                          ? "Urgent"
                          : index % 3 == 0
                              ? "Waiting"
                              : index % 2 == 0
                                  ? "In Consultation"
                                  : "Completed",
                      onEdit: () {},
                      onDelete: () {},
                    );
                  },
                ),
              ),

              // Pagination
              const Padding(
                padding: EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.arrow_back_ios, size: 16),
                    SizedBox(width: 4),
                    Text("1  2  3  ..."),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
