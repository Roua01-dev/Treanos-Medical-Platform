import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';

class UpdateMedicationDialog extends StatefulWidget {
  final Map<String, dynamic> medication;
  final Function(Map<String, dynamic>) onUpdate;

  const UpdateMedicationDialog({
    super.key,
    required this.medication,
    required this.onUpdate,
  });

  @override
  State<UpdateMedicationDialog> createState() => _UpdateMedicationDialogState();
}

class _UpdateMedicationDialogState extends State<UpdateMedicationDialog> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs
  late TextEditingController _nameController;
  late TextEditingController _genericNameController;
  late TextEditingController _internalCodeController;
  late TextEditingController _brandNamesController;
  late TextEditingController _manufacturerNameController;
  late TextEditingController _manufacturerCountryController;
  late TextEditingController _formController;
  late TextEditingController _ingredientController;
  late TextEditingController _strengthController;
  late TextEditingController _routeController;
  late TextEditingController _storageConditionsController;
  late TextEditingController _shelfLifeController;
  late TextEditingController _dosageController;
  late TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController =
        TextEditingController(text: widget.medication['name'] ?? '');
    _genericNameController =
        TextEditingController(text: widget.medication['genericName'] ?? '');
    _internalCodeController =
        TextEditingController(text: widget.medication['code'] ?? '');
    _brandNamesController =
        TextEditingController(text: widget.medication['brandNames'] ?? '');
    _manufacturerNameController = TextEditingController(
        text: widget.medication['manufacturerName'] ?? '');
    _manufacturerCountryController = TextEditingController(
        text: widget.medication['manufacturerCountry'] ?? '');
    _formController =
        TextEditingController(text: widget.medication['form'] ?? '');
    _ingredientController =
        TextEditingController(text: widget.medication['ingredient'] ?? '');
    _strengthController =
        TextEditingController(text: widget.medication['strength'] ?? '');
    _dosageController =
        TextEditingController(text: widget.medication['dosage'] ?? '');
    _routeController =
        TextEditingController(text: widget.medication['route'] ?? '');
    _storageConditionsController = TextEditingController(
        text: widget.medication['storageConditions'] ?? '');
    _shelfLifeController =
        TextEditingController(text: widget.medication['shelfLife'] ?? '');
    _stockController = TextEditingController(
        text: widget.medication['stock']?.toString() ?? '0');
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    _nameController.dispose();
    _genericNameController.dispose();
    _internalCodeController.dispose();
    _brandNamesController.dispose();
    _manufacturerNameController.dispose();
    _manufacturerCountryController.dispose();
    _formController.dispose();
    _ingredientController.dispose();
    _strengthController.dispose();
    _routeController.dispose();
    _storageConditionsController.dispose();
    _shelfLifeController.dispose();
    _dosageController.dispose();
    _stockController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.textWhite,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        width: MediaQuery.of(context).size.width * 0.8,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Update Medication',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
                const SizedBox(height: 20),

                // 📌 IDENTIFICATION
                _sectionTitle("Identification"),
                const SizedBox(height: 8),
                _rowFields([
                  AppFormField(
                    controller: _nameController,
                    label: 'Name',
                    required: true,
                  ),
                  AppFormField(
                    controller: _genericNameController,
                    label: 'Generic Name',
                  ),
                ]),
                const SizedBox(height: 16),
                _rowFields([
                  AppFormField(
                    controller: _brandNamesController,
                    label: 'Brand Names',
                  ),
                  AppFormField(
                    controller: _internalCodeController,
                    label: 'Internal Code',
                  ),
                ]),
                const SizedBox(height: 16),
                _rowFields([
                  AppFormField(
                    controller: _manufacturerNameController,
                    label: 'Manufacturer Name',
                  ),
                  AppFormField(
                    controller: _manufacturerCountryController,
                    label: 'Manufacturer Country',
                  ),
                ]),

                const SizedBox(height: 24),

                // ⚗️ PHARMACEUTICAL PROPERTIES
                _sectionTitle("Pharmaceutical Properties"),
                const SizedBox(height: 8),
                _rowFields([
                  AppFormField(
                    controller: _formController,
                    label: 'Form',
                  ),
                  AppFormField(
                    controller: _dosageController,
                    label: 'Dosage',
                  ),
                  AppFormField(
                    controller: _ingredientController,
                    label: 'Ingredient',
                  ),
                ]),
                const SizedBox(height: 16),
                _rowFields([
                  AppFormField(
                    controller: _strengthController,
                    label: 'Strength',
                  ),
                  AppFormField(
                    controller: _routeController,
                    label: 'Route',
                  ),
                ]),
                const SizedBox(height: 16),
                _rowFields([
                  AppFormField(
                    controller: _storageConditionsController,
                    label: 'Storage Conditions',
                  ),
                  AppFormField(
                    controller: _shelfLifeController,
                    label: 'Shelf Life',
                  ),
                ]),

                const SizedBox(height: 24),

                // 📦 STOCK
                _sectionTitle("Stock"),
                const SizedBox(height: 8),
                _rowFields([
                  AppFormField(
                    controller: _stockController,
                    label: 'Stock Quantity',
                    keyboardType: TextInputType.number,
                  ),
                ]),

                const SizedBox(height: 30),

                // Actions buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 16),
                    PrimaryButton(
                      text: 'Update',
                      onPressed: _updateMedication,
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

  void _updateMedication() {
    if (_formKey.currentState!.validate()) {
      widget.onUpdate({
        // Identification
        'name': _nameController.text,
        'genericName': _genericNameController.text,
        'code': _internalCodeController.text,
        'brandNames': _brandNamesController.text,
        'manufacturerName': _manufacturerNameController.text,
        'manufacturerCountry': _manufacturerCountryController.text,

        // Pharmaceutical Properties
        'form': _formController.text,
        'dosage': _dosageController.text,
        'ingredient': _ingredientController.text,
        'strength': _strengthController.text,
        'route': _routeController.text,
        'storageConditions': _storageConditionsController.text,
        'shelfLife': _shelfLifeController.text,

        // Stock
        'stock': int.tryParse(_stockController.text) ?? 0,
      });
      Navigator.of(context).pop();
    }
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
        children: fields
            .map((field) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: field,
                  ),
                ))
            .toList(),
      ),
    );
  }
}
