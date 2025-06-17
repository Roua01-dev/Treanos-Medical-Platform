import 'package:flutter/material.dart';
import 'package:frontend/core/constants/add_button.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import '../../../core/constants/button_styles.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/form_styles.dart';

class PrescriptionStep extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onComplete;

  const PrescriptionStep({
    super.key,
    required this.onBack,
    required this.onComplete,
  });

  @override
  State<PrescriptionStep> createState() => _PrescriptionStepState();
}

class _PrescriptionStepState extends State<PrescriptionStep> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _prescriptionType = 'Regular';
  String? _prescriptionStatus = 'Active';
  int _validityDays = 30;

  final List<Map<String, dynamic>> _medications = [];
  final List<String> _availableMedications = [
    'Paracetamol 500mg',
    'Ibuprofen 400mg',
    'Amoxicillin 250mg',
    'Omeprazole 20mg',
    'Salbutamol Inhaler',
    'Metformin 500mg'
  ];

  Widget _buildCard(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: AppFormStyles.wrapWithShadow(
        Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  Widget _buildMedicationForm(int index) {
    final medication = _medications[index];

    // To avoid rebuilding controllers unnecessarily, use local TextEditingControllers inside build is not recommended,
    // but keeping your logic as is (you might want to refactor for better state management in the future).

    return _buildCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: medication['name'],
                decoration: AppFormStyles.inputDecoration("Medication"),
                items: _availableMedications.map((med) {
                  return DropdownMenuItem(
                    value: med,
                    child: Text(med),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _medications[index]['name'] = value;
                  });
                },
                validator: (value) => value == null ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: TextEditingController(text: medication['dosage']),
                decoration: AppFormStyles.inputDecoration("Dosage"),
                onChanged: (value) {
                  setState(() {
                    _medications[index]['dosage'] = value;
                  });
                },
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller:
                    TextEditingController(text: medication['frequency']),
                decoration: AppFormStyles.inputDecoration("Frequency"),
                onChanged: (value) {
                  setState(() {
                    _medications[index]['frequency'] = value;
                  });
                },
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: TextEditingController(text: medication['duration']),
                decoration: AppFormStyles.inputDecoration("Duration"),
                onChanged: (value) {
                  setState(() {
                    _medications[index]['duration'] = value;
                  });
                },
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: TextEditingController(text: medication['instructions']),
          decoration: AppFormStyles.inputDecoration("Special Instructions"),
          onChanged: (value) {
            setState(() {
              _medications[index]['instructions'] = value;
            });
          },
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.primaryVariant),
              onPressed: () {
                setState(() {
                  _medications.removeAt(index);
                });
              },
            ),
          ],
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Prescription Header
                _buildCard(Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _prescriptionType,
                        decoration:
                            AppFormStyles.inputDecoration("Prescription Type"),
                        items: const [
                          'Regular',
                          'Emergency',
                          'Hospital',
                          'Discharge',
                          'Renewal'
                        ].map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _prescriptionType = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _prescriptionStatus,
                        decoration: AppFormStyles.inputDecoration("Status"),
                        items: const [
                          'Active',
                          'Completed',
                          'Cancelled',
                          'Expired',
                          'Pending'
                        ].map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _prescriptionStatus = value;
                          });
                        },
                      ),
                    ),
                  ],
                )),

                // Validity Days
                _buildCard(Row(
                  children: [
                    const Text("Validity: ", style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: Slider(
                        value: _validityDays.toDouble(),
                        min: 1,
                        max: 90,
                        divisions: 89,
                        label: "$_validityDays days",
                        activeColor: AppColors.primaryVariant,
                        onChanged: (value) {
                          setState(() {
                            _validityDays = value.toInt();
                          });
                        },
                      ),
                    ),
                    Text("$_validityDays days",
                        style: const TextStyle(fontSize: 14)),
                  ],
                )),

                // Medications List
                ..._medications.asMap().entries.map((entry) {
                  return _buildMedicationForm(entry.key);
                }).toList(),

                // Add Medication Button
                Center(
                  child: AddButton(
                    text: "Add Medication",
                    onPressed: () {
                      setState(() {
                        _medications.add({
                          'name': null,
                          'dosage': '',
                          'frequency': '',
                          'duration': '',
                          'instructions': '',
                        });
                      });
                    },
                    icon: Icons.add,
                  ),
                ),

                const SizedBox(height: 20),

                // Notes
                _buildCard(TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration:
                      AppFormStyles.inputDecoration("Prescription Notes"),
                )),

                const SizedBox(height: 24),

                // Navigation Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SecondaryButton(
                      text: "Back",
                      onPressed: widget.onBack,
                    ),
                    const SizedBox(width: 16),
                    PrimaryButton(
                      text: "Complete Prescription",
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          if (_medications.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Please add at least one medication")),
                            );
                            return;
                          }
                          widget.onComplete();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
