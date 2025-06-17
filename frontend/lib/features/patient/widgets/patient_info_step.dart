import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/form_styles.dart';

class PatientInfoStep extends StatefulWidget {
  final VoidCallback onNext;
  const PatientInfoStep({super.key, required this.onNext});

  @override
  State<PatientInfoStep> createState() => _PatientInfoStepState();
}

class _PatientInfoStepState extends State<PatientInfoStep> {
  final _formKey = GlobalKey<FormState>();
  final _dateOfBirthController = TextEditingController();
  final _registrationDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _registrationDateController.text = DateFormat('yyyy-MM-dd').format(now);
  }

  Widget _buildTextField(String label, {bool required = false}) {
    return AppFormStyles.wrapWithShadow(
      TextFormField(
        decoration: AppFormStyles.inputDecoration(label),
        validator: required
            ? (value) => (value == null || value.isEmpty)
                ? 'This field is required'
                : null
            : null,
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> options,
      {bool required = false}) {
    return AppFormStyles.wrapWithShadow(
      DropdownButtonFormField<String>(
        decoration: AppFormStyles.inputDecoration(label),
        items: options
            .map((value) => DropdownMenuItem(value: value, child: Text(value)))
            .toList(),
        onChanged: (_) {},
        validator: required
            ? (value) => (value == null || value.isEmpty)
                ? 'Please select a value'
                : null
            : null,
      ),
    );
  }

  Widget _buildDatePickerField(
    String label,
    TextEditingController controller, {
    bool required = false,
  }) {
    return AppFormStyles.wrapWithShadow(
      TextFormField(
        controller: controller,
        readOnly: true,
        decoration: AppFormStyles.inputDecoration(label,
            suffixIcon: const Icon(Icons.calendar_today)),
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime(1990),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (picked != null) {
            controller.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          }
        },
        validator: required
            ? (value) =>
                (value == null || value.isEmpty) ? 'Date is required' : null
            : null,
      ),
    );
  }

  @override
  void dispose() {
    _dateOfBirthController.dispose();
    _registrationDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 30),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      SizedBox(
                        width: 350,
                        child: _buildTextField("First Name", required: true),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildTextField("Last Name", required: true),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildTextField("Email", required: true),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildDropdownField(
                            "Gender", ["Male", "Female", "Other"],
                            required: true),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildDatePickerField(
                            "Date of Birth", _dateOfBirthController,
                            required: true),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildDropdownField("Civil Status",
                            ["Single", "Married", "Divorced", "Widowed"],
                            required: false),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildTextField("Phone Number", required: false),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildTextField("Emergency Contact",
                            required: false),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildTextField("Address", required: false),
                      ),
                      SizedBox(
                        width: 350,
                        child: _buildDatePickerField(
                            "Date of Registration", _registrationDateController,
                            required: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SecondaryButton(
                        text: "Cancel",
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      const SizedBox(width: 16),
                      PrimaryButton(
                        text: "Next",
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            widget.onNext();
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
      ),
    );
  }
}
