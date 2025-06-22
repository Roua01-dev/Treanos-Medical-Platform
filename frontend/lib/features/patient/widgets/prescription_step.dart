// lib/features/patient/widgets/prescription_step.dart - VERSION AMÉLIORÉE
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend/core/constants/add_button.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/features/prescription/providers/medication_provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/form_styles.dart';

class PrescriptionStep extends StatefulWidget {
  final Function(Map<String, dynamic>) onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  const PrescriptionStep({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  @override
  State<PrescriptionStep> createState() => _PrescriptionStepState();
}

class _PrescriptionStepState extends State<PrescriptionStep> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();

  String? _prescriptionType = 'Regular';
  String? _prescriptionStatus = 'Active';
  int _validityDays = 30;

  final List<Map<String, dynamic>> _medications = [];
  List<Map<String, dynamic>> _filteredMedications = [];
  bool _showMedicationList = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicationProvider>().loadMedications();
    });
  }

  void _filterMedications(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredMedications = [];
        _showMedicationList = false;
      });
      return;
    }

    final provider = context.read<MedicationProvider>();
    final allMedications = provider.medicationsAsMap;

    setState(() {
      _filteredMedications = allMedications
          .where((med) =>
              med['name']
                  .toString()
                  .toLowerCase()
                  .contains(query.toLowerCase()) ||
              med['genericName']
                  .toString()
                  .toLowerCase()
                  .contains(query.toLowerCase()))
          .take(10)
          .toList();
      _showMedicationList = _filteredMedications.isNotEmpty;
    });
  }

  void _addMedicationFromDatabase(Map<String, dynamic> selectedMed) {
    setState(() {
      _medications.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'medicationType': 'database',
        'medicationId': selectedMed['id'],
        'name': selectedMed['name'],
        'genericName': selectedMed['genericName'] ?? '',
        'defaultDosage': selectedMed['dosage'] ?? '',
        'form': selectedMed['form'] ?? '',
        'strength': '',
        'frequency': '',
        'duration': '',
        'route': 'Oral',
        'timing': '',
        'instructions': '',
        'asNeeded': false,
        'prescribed': 0,
        'dispensed': 0,
        'allowedRefills': 0,
        'remainingRefills': 0,
      });

      _searchController.clear();
      _filteredMedications = [];
      _showMedicationList = false;
    });
  }

  void _addCustomMedication() {
    setState(() {
      _medications.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'medicationType': 'custom',
        'customName': '',
        'customDescription': '',
        'strength': '',
        'frequency': '',
        'duration': '',
        'route': 'Oral',
        'timing': '',
        'instructions': '',
        'asNeeded': false,
        'prescribed': 0,
        'dispensed': 0,
        'allowedRefills': 0,
        'remainingRefills': 0,
      });
    });
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  void _saveAndProceed() {
    if (!_formKey.currentState!.validate()) return;

    // Validate each medication
    for (int i = 0; i < _medications.length; i++) {
      final med = _medications[i];

      if (med['medicationType'] == 'custom' &&
          med['customName'].toString().trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Please enter medication name for item ${i + 1}"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (med['strength'].toString().trim().isEmpty ||
          med['frequency'].toString().trim().isEmpty ||
          med['duration'].toString().trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Please complete dosage for medication ${i + 1}"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    final prescriptionData = <String, dynamic>{
      'prescriptionInfo': {
        'type': _prescriptionType,
        'status': _prescriptionStatus,
        'date': DateTime.now().toIso8601String(),
        'time': TimeOfDay.now().format(context),
        'validityDays': _validityDays,
        'notes':
            _notesController.text.isNotEmpty ? _notesController.text : null,
      },
      'medications': _medications.map((med) {
        if (med['medicationType'] == 'database') {
          return {
            'medication': med['medicationId'],
            'dosage': {
              'strength': med['strength'],
              'form': med['form'],
              'frequency': med['frequency'],
              'duration': med['duration'],
              'route': med['route'],
              'timing': med['timing'],
              'asNeeded': med['asNeeded'],
              'instructions': med['instructions'],
            },
            'quantity': {
              'prescribed': med['prescribed'],
              'dispensed': med['dispensed'],
            },
            'refills': {
              'allowed': med['allowedRefills'],
              'remaining': med['remainingRefills'],
            },
          };
        } else {
          return {
            'customMedication': {
              'name': med['customName'],
              'description': med['customDescription'],
            },
            'dosage': {
              'strength': med['strength'],
              'frequency': med['frequency'],
              'duration': med['duration'],
              'route': med['route'],
              'timing': med['timing'],
              'asNeeded': med['asNeeded'],
              'instructions': med['instructions'],
            },
            'quantity': {
              'prescribed': med['prescribed'],
              'dispensed': med['dispensed'],
            },
            'refills': {
              'allowed': med['allowedRefills'],
              'remaining': med['remainingRefills'],
            },
          };
        }
      }).toList(),
    };

    widget.onNext(prescriptionData);
  }

  void _skipPrescription() {
    final emptyPrescriptionData = <String, dynamic>{
      'prescriptionInfo': {
        'type': 'Regular',
        'status': 'Pending',
        'date': DateTime.now().toIso8601String(),
        'time': TimeOfDay.now().format(context),
        'validityDays': 30,
        'notes': 'Prescription to be completed later',
      },
      'medications': <Map<String, dynamic>>[],
    };

    widget.onNext(emptyPrescriptionData);
  }

  Widget _buildCard(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: child,
    );
  }

  Widget _buildMedicationForm(int index) {
    final medication = _medications[index];
    final isCustom = medication['medicationType'] == 'custom';

    return _buildCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with medication type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isCustom ? Icons.edit : Icons.medication,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Medication ${index + 1}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isCustom
                          ? Colors.orange.withOpacity(0.2)
                          : Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isCustom ? 'Custom' : 'Database',
                      style: TextStyle(
                        fontSize: 10,
                        color:
                            isCustom ? Colors.orange[800] : Colors.green[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _removeMedication(index),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Medication name
          if (isCustom) ...[
            TextFormField(
              initialValue: medication['customName'],
              decoration: AppFormStyles.inputDecoration("Medication name *"),
              onChanged: (value) {
                setState(() {
                  _medications[index]['customName'] = value;
                });
              },
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Name required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              initialValue: medication['customDescription'],
              decoration: AppFormStyles.inputDecoration("Description"),
              onChanged: (value) {
                setState(() {
                  _medications[index]['customDescription'] = value;
                });
              },
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medication['name'] ?? 'Selected medication',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (medication['genericName']?.isNotEmpty == true)
                    Text(
                      'Generic: ${medication['genericName']}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  if (medication['defaultDosage']?.isNotEmpty == true)
                    Text(
                      'Suggested: ${medication['defaultDosage']}',
                      style: TextStyle(
                        color: Colors.blue[600],
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Dosage information
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: medication['strength'],
                  decoration: AppFormStyles.inputDecoration("Strength *"),
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['strength'] = value;
                    });
                  },
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: medication['frequency'],
                  decoration: AppFormStyles.inputDecoration("Frequency *"),
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['frequency'] = value;
                    });
                  },
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: medication['duration'],
                  decoration: AppFormStyles.inputDecoration("Duration *"),
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['duration'] = value;
                    });
                  },
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: medication['route'],
                  decoration: AppFormStyles.inputDecoration("Route"),
                  items: const [
                    'Oral',
                    'Sublingual',
                    'Topical',
                    'IV',
                    'IM',
                    'SC',
                    'Rectal',
                    'Inhalation',
                    'Other'
                  ].map((route) {
                    return DropdownMenuItem(
                      value: route,
                      child: Text(route),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['route'] = value!;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Instructions and timing
          TextFormField(
            initialValue: medication['timing'],
            decoration: AppFormStyles.inputDecoration("Timing"),
            onChanged: (value) {
              setState(() {
                _medications[index]['timing'] = value;
              });
            },
          ),

          const SizedBox(height: 10),

          TextFormField(
            initialValue: medication['instructions'],
            decoration: AppFormStyles.inputDecoration("Special instructions"),
            maxLines: 2,
            onChanged: (value) {
              setState(() {
                _medications[index]['instructions'] = value;
              });
            },
          ),

          const SizedBox(height: 10),

          // Quantities and refills
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: medication['prescribed'].toString(),
                  decoration: AppFormStyles.inputDecoration("Quantity"),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['prescribed'] =
                          int.tryParse(value) ?? 0;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: medication['allowedRefills'].toString(),
                  decoration: AppFormStyles.inputDecoration("Refills"),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _medications[index]['allowedRefills'] =
                          int.tryParse(value) ?? 0;
                      _medications[index]['remainingRefills'] =
                          int.tryParse(value) ?? 0;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // As needed
          SwitchListTile(
            title: const Text('As needed (PRN)'),
            value: medication['asNeeded'],
            onChanged: (value) {
              setState(() {
                _medications[index]['asNeeded'] = value;
              });
            },
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationSearch() {
    return _buildCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add medications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),

          // Database search
          TextFormField(
            controller: _searchController,
            decoration: AppFormStyles.inputDecoration(
              "Search in database...",
              suffixIcon: const Icon(Icons.search),
            ),
            onChanged: _filterMedications,
          ),

          // Search results
          if (_showMedicationList) ...[
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Consumer<MedicationProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: _filteredMedications.length,
                    itemBuilder: (context, index) {
                      final med = _filteredMedications[index];
                      return ListTile(
                        title: Text(med['name']),
                        subtitle: Text(
                            '${med['genericName'] ?? ''} - ${med['dosage'] ?? ''}'),
                        trailing: const Icon(Icons.add_circle,
                            color: AppColors.primary),
                        onTap: () => _addMedicationFromDatabase(med),
                      );
                    },
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Add buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _addCustomMedication,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Add Custom'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
                // Prescription details
                _buildCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prescription Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _prescriptionType,
                              decoration: AppFormStyles.inputDecoration("Type"),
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
                              decoration:
                                  AppFormStyles.inputDecoration("Status"),
                              items: const ['Active', 'Draft', 'Pending']
                                  .map((status) {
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
                      ),
                      const SizedBox(height: 12),
                      // Validity Days
                      Row(
                        children: [
                          const Text("Valid for: ",
                              style: TextStyle(fontSize: 14)),
                          Expanded(
                            child: Slider(
                              value: _validityDays.toDouble(),
                              min: 1,
                              max: 90,
                              divisions: 89,
                              label: "$_validityDays days",
                              activeColor: AppColors.primary,
                              onChanged: (value) {
                                setState(() {
                                  _validityDays = value.toInt();
                                });
                              },
                            ),
                          ),
                          Text("$_validityDays days",
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Medication search and add
                _buildMedicationSearch(),

                // Medications list
                if (_medications.isNotEmpty) ...[
                  // Add more medication button at top of list
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Focus search field to add another medication
                              FocusScope.of(context).requestFocus(FocusNode());
                              _searchController.clear();
                              _filteredMedications = [];
                              _showMedicationList = false;
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Another Medication'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.primary.withOpacity(0.1),
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Medications forms
                  ..._medications.asMap().entries.map((entry) {
                    return _buildMedicationForm(entry.key);
                  }).toList(),
                ],

                const SizedBox(height: 16),

                // Notes
                _buildCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Additional Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: AppFormStyles.inputDecoration(
                            "Add special instructions or notes..."),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SecondaryButton(
                      text: "Back",
                      onPressed: widget.onBack,
                    ),
                    if (_medications.isEmpty)
                      ElevatedButton.icon(
                        onPressed: _skipPrescription,
                        icon: const Icon(Icons.schedule, size: 18),
                        label: const Text('Save Empty'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    if (_medications.isNotEmpty)
                      PrimaryButton(
                        text: "Save Prescription",
                        onPressed: _saveAndProceed,
                      ),
                    if (_medications.isEmpty)
                      PrimaryButton(
                        text: "Complete",
                        onPressed: _skipPrescription,
                      ),
                  ],
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
