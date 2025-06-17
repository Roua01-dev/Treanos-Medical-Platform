import 'package:flutter/material.dart';
import 'package:frontend/features/patient/widgets/consultation_step.dart';
import 'package:frontend/features/patient/widgets/health_assessment_step.dart';
import 'package:frontend/features/patient/widgets/patient_info_step.dart';
import 'package:frontend/features/patient/widgets/prescription_step.dart';
import 'package:frontend/features/patient/widgets/vitals_step.dart';

class AddPatientScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AddPatientScreen({super.key, required this.onBack});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  int _currentStep = 1;

  void _onStepTapped(int step) {
    setState(() {
      _currentStep = step;
    });
  }

  Widget _buildStep(int stepNumber, String title) {
    bool isActive = _currentStep == stepNumber;

    return GestureDetector(
      onTap: () => _onStepTapped(stepNumber),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: isActive
                  ? const Color.fromARGB(
                      255, 76, 159, 215) // Replace with your desired blue color
                  : const Color.fromARGB(255, 255, 255, 255),
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: Color.fromARGB(255, 0, 0, 0),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getCurrentStepContent() {
    switch (_currentStep) {
      case 1:
        return PatientInfoStep(
          onNext: () {
            setState(() {
              _currentStep = 2; // Passe à l'étape des Vitals
            });
          },
        );
      case 2:
        return VitalsStep(
          onNext: () {
            setState(() {
              _currentStep = 3; // Passe à Health Assessment
            });
          },
        );

      case 3:
        return HealthAssessmentStep(
          onNext: () {
            setState(() {
              _currentStep = 4; // 👈 Passe à Consultation
            });
          },
        );
      case 4:
        return ConsultationStep(
          onNext: () => setState(() => _currentStep = 5),
          onBack: () => setState(() => _currentStep = 3),
        );
      case 5:
        return PrescriptionStep(
          onBack: () => setState(() => _currentStep = 4),
          onComplete: () {
            // Sauvegarder la prescription et terminer
            Navigator.of(context).pop(); // Ou autre logique
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Back button
        Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(4),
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

        // Stepper navigation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Add Patient",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Blue line behind steps
                    Positioned.fill(
                      top: -20,
                      child: Center(
                        child: Container(
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 50),
                          color: const Color.fromARGB(80, 100, 180, 246),
                        ),
                      ),
                    ),
                    // Steps on top
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStep(1, "Patient informations"),
                        _buildStep(2, "Vitals"),
                        _buildStep(3, "Health assessment"),
                        _buildStep(4, "Consultation"),
                        _buildStep(5, "Prescription"),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Dynamic content area
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            color: const Color.fromARGB(255, 255, 255, 255),
            child: _getCurrentStepContent(),
          ),
        ),
      ],
    );
  }
}
