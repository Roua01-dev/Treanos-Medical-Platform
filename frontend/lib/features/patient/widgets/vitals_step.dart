import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';

class VitalsStep extends StatefulWidget {
  final VoidCallback onNext;
  const VitalsStep({super.key, required this.onNext});

  @override
  State<VitalsStep> createState() => _VitalsStepState();
}

class _VitalsStepState extends State<VitalsStep> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour récupérer les valeurs si besoin
  final _bloodGlucoseController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _oxygenSaturationController = TextEditingController();
  final _bloodPressureController = TextEditingController();
  final _respiratoryRateController = TextEditingController();
  final _bodyTemperatureController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  @override
  void dispose() {
    // Toujours bien libérer les contrôleurs
    _bloodGlucoseController.dispose();
    _heartRateController.dispose();
    _oxygenSaturationController.dispose();
    _bloodPressureController.dispose();
    _respiratoryRateController.dispose();
    _bodyTemperatureController.dispose();
    _weightController.dispose();
    _heightController.dispose();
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
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Blood Glucose Level",
                          keyboardType: TextInputType.number,
                          controller: _bloodGlucoseController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Heart Rate",
                          keyboardType: TextInputType.number,
                          controller: _heartRateController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Oxygen Saturation",
                          keyboardType: TextInputType.number,
                          controller: _oxygenSaturationController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Blood Pressure",
                          keyboardType:
                              TextInputType.text, // par exemple "120/80"
                          controller: _bloodPressureController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Respiratory Rate",
                          keyboardType: TextInputType.number,
                          controller: _respiratoryRateController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Body Temperature",
                          keyboardType: TextInputType.number,
                          controller: _bodyTemperatureController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Weight",
                          keyboardType: TextInputType.number,
                          controller: _weightController,
                          required: true,
                        ),
                      ),
                      SizedBox(
                        width: 350,
                        child: AppFormField(
                          label: "Height",
                          keyboardType: TextInputType.number,
                          controller: _heightController,
                          required: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SecondaryButton(
                        text: "Back",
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
