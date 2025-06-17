import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';
import '../../../core/constants/button_styles.dart';
import '../../../core/constants/colors.dart';

class MedicationForm extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onCancel;

  const MedicationForm({
    super.key,
    required this.onBack,
    required this.onCancel,
  });

  @override
  State<MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends State<MedicationForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _genericNameController = TextEditingController();
  final _internalCodeController = TextEditingController();
  final _brandNamesController = TextEditingController();
  final _manufacturerNameController = TextEditingController();
  final _manufacturerCountryController = TextEditingController();
  final _formController = TextEditingController();
  final _ingredientController = TextEditingController();
  final _strengthController = TextEditingController();
  final _routeController = TextEditingController();
  final _storageConditionsController = TextEditingController();
  final _shelfLifeController = TextEditingController();
  final _dosageController = TextEditingController();
  final _stockController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // 🔙 Back Button
              Container(
                alignment: Alignment.centerLeft,
                padding:
                    const EdgeInsets.only(bottom: 24), // Augmenté de 16 à 24
                child: ElevatedButton.icon(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Back to list"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(137, 238, 238, 238),
                    foregroundColor: Colors.black,
                    elevation: 0,
                  ),
                ),
              ),

              // 📌 IDENTIFICATION
              _sectionTitle("Identification"),
              const SizedBox(height: 8), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _nameController,
                  label: 'Name',
                  required: true,
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _genericNameController,
                  label: 'Generic Name',
                ),
              ]),
              const SizedBox(height: 16), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _brandNamesController,
                  label: 'Brand Names',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _internalCodeController,
                  label: 'Internal Code',
                ),
              ]),
              const SizedBox(height: 16), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _manufacturerNameController,
                  label: 'Manufacturer Name',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _manufacturerCountryController,
                  label: 'Manufacturer Country',
                ),
              ]),

              const SizedBox(height: 24), // Augmenté de 20 à 24

              // ⚗️ PHARMACEUTICAL PROPERTIES
              _sectionTitle("Pharmaceutical Properties"),
              const SizedBox(height: 8), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _formController,
                  label: 'Form',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _ingredientController,
                  label: 'Ingredient',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _dosageController,
                  label: 'Dosage',
                ),
              ]),
              const SizedBox(height: 16), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _strengthController,
                  label: 'Strength',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _routeController,
                  label: 'Route',
                ),
              ]),
              const SizedBox(height: 16), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _storageConditionsController,
                  label: 'Storage Conditions',
                ),
                const SizedBox(width: 16), // Ajouté
                AppFormField(
                  controller: _shelfLifeController,
                  label: 'Shelf Life',
                ),
              ]),

              const SizedBox(height: 24), // Augmenté de 20 à 24

              // 📦 STOCK
              _sectionTitle("Stock"),
              const SizedBox(height: 8), // Ajouté
              _rowFields([
                AppFormField(
                  controller: _stockController,
                  label: 'Stock Quantity',
                  keyboardType: TextInputType.number,
                ),
              ]),

              const SizedBox(height: 24), // Augmenté de 20 à 24

              // ✅ Save & Cancel buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Cancel
                  SecondaryButton(
                    text: 'Cancel',
                    onPressed: widget.onCancel,
                  ),
                  const SizedBox(width: 16),
                  // Save
                  PrimaryButton(
                    text: 'Save',
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Medication saved successfully!')),
                        );
                        widget.onBack();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.secondary,
        ),
      ),
    );
  }

  Widget _rowFields(List<Widget> fields) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: fields.map((field) {
          // On ignore les SizedBox qui servent d'espacement
          if (field is SizedBox) return field;
          return Expanded(child: field);
        }).toList(),
      ),
    );
  }
}
