import 'package:flutter/material.dart';
import 'package:frontend/core/constants/add_button.dart';
import 'package:frontend/core/constants/button_styles.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/core/constants/form_styles.dart';

import 'package:frontend/features/prescription/widgets/update_medication_dialog.dart';
import '../widgets/medication_header.dart';
import '../widgets/medication_row.dart';

class MedicationListScreen extends StatefulWidget {
  final VoidCallback onAddMedicationPressed;

  const MedicationListScreen({super.key, required this.onAddMedicationPressed});

  @override
  State<MedicationListScreen> createState() => _MedicationListScreenState();
}

class _MedicationListScreenState extends State<MedicationListScreen> {
  List<Map<String, dynamic>> medications = [
    {
      'name': 'Paracetamol',
      'code': 'INT-001',
      'dosage': '500mg',
      'form': 'Tablet',
      'stock': 120
    },
    {
      'name': 'Ibuprofen',
      'code': 'INT-002',
      'dosage': '400mg',
      'form': 'Capsule',
      'stock': 80
    },
    {
      'name': 'Amoxicillin',
      'code': 'INT-003',
      'dosage': '250mg',
      'form': 'Suspension',
      'stock': 50
    },
    {
      'name': 'Cetirizine',
      'code': 'INT-004',
      'dosage': '10mg',
      'form': 'Tablet',
      'stock': 200
    },
    {
      'name': 'Azithromycin',
      'code': 'INT-005',
      'dosage': '500mg',
      'form': 'Tablet',
      'stock': 60
    },
    {
      'name': 'Diclofenac',
      'code': 'INT-006',
      'dosage': '75mg',
      'form': 'Injection',
      'stock': 45
    },
    {
      'name': 'Loratadine',
      'code': 'INT-007',
      'dosage': '10mg',
      'form': 'Tablet',
      'stock': 95
    },
    {
      'name': 'Vitamin C',
      'code': 'INT-008',
      'dosage': '1000mg',
      'form': 'Tablet',
      'stock': 150
    },
  ];

  void _editMedication(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateMedicationDialog(
          medication: medications[index],
          onUpdate: (updatedMed) {
            setState(() {
              medications[index] = updatedMed;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textWhite,
      appBar: AppBar(
        backgroundColor: AppColors.textWhite,
        elevation: 0,
        title: const Text(
          'Medication List',
          style: TextStyle(color: AppColors.textBlack),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AddButton(
              text: 'Add Medication',
              icon: Icons.add,
              onPressed: widget.onAddMedicationPressed,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.textWhite,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const MedicationTableHeader(),
              const Divider(height: 1, thickness: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: medications.length,
                  itemBuilder: (context, index) {
                    return MedicationRow(
                      medication: medications[index],
                      onEditPressed: () => _editMedication(index),
                      onDeletePressed: () {
                        setState(() {
                          medications.removeAt(index);
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
