import 'package:flutter/material.dart';
import 'package:frontend/core/constants/add_button.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/button_styles.dart';
import '../../../core/constants/form_styles.dart';
import '../../../core/constants/colors.dart';

class ConsultationStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const ConsultationStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<ConsultationStep> createState() => _ConsultationStepState();
}

class _ConsultationStepState extends State<ConsultationStep> {
  final _formKey = GlobalKey<FormState>();
  final _symptomController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _symptoms = [];
  final List<String> _diagnoses = [];

  String? _consultationType;
  String? _consultationStatus;
  DateTime? _startTime;
  DateTime? _endTime;
  bool _consultationStarted = false;
  bool _consultationVisible = false;

  Widget _buildCard(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  Widget _buildStartEndButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() {
            if (!_consultationStarted) {
              _startTime = DateTime.now();
              _consultationStarted = true;
              _consultationVisible = true;
            } else {
              _endTime = DateTime.now();
              _consultationStarted = false;
            }
          });
        },
        icon: Icon(_consultationStarted ? Icons.stop : Icons.play_arrow),
        label: Text(
          _consultationStarted ? "End Consultation" : "Start Consultation",
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _consultationStarted
              ? const Color.fromARGB(255, 227, 140, 134)
              : AppColors.primaryVariant,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildTimeTracker() {
    if (_startTime == null) return const SizedBox();
    return _buildCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          readOnly: true,
          controller: TextEditingController(
            text: DateFormat('yyyy-MM-dd').format(_startTime!),
          ),
          decoration: AppFormStyles.inputDecoration("Consultation Date"),
          validator: (value) => _startTime == null ? 'Required' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                readOnly: true,
                controller: TextEditingController(
                  text: DateFormat('HH:mm').format(_startTime!),
                ),
                decoration: AppFormStyles.inputDecoration("Start Time"),
                validator: (value) => _startTime == null ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                readOnly: true,
                controller: TextEditingController(
                  text: _endTime != null
                      ? DateFormat('HH:mm').format(_endTime!)
                      : 'In Progress',
                ),
                decoration: AppFormStyles.inputDecoration("End Time"),
                validator: (value) => _endTime == null ? 'Required' : null,
              ),
            ),
          ],
        ),
      ],
    ));
  }

  Widget _buildDynamicList(TextEditingController controller, List<String> items,
      String placeholder, String errorText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                decoration: AppFormStyles.inputDecoration(placeholder),
              ),
            ),
            const SizedBox(width: 10),
            AddButton(
              text: '',
              icon: Icons.add,
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    items.add(controller.text.trim());
                    controller.clear();
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Text(
            errorText,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .asMap()
              .entries
              .map((entry) => Chip(
                    label: Text(entry.value),
                    onDeleted: () {
                      setState(() => items.removeAt(entry.key));
                    },
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    List<String> options,
    String? value,
    void Function(String?) onChanged, {
    bool required = false,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: AppFormStyles.inputDecoration(label),
      items: options
          .map((option) => DropdownMenuItem(value: option, child: Text(option)))
          .toList(),
      onChanged: onChanged,
      validator: required
          ? (value) => value == null ? 'Please select $label' : null
          : null,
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
                _buildStartEndButton(),
                const SizedBox(height: 20),
                if (_consultationVisible) ...[
                  _buildTimeTracker(),
                  _buildCard(
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownField(
                                "Consultation Type",
                                [
                                  'Bilan',
                                  'Test',
                                  'Consultation',
                                  'Control',
                                  'Follow-up',
                                  'Emergency',
                                ],
                                _consultationType,
                                (val) =>
                                    setState(() => _consultationType = val),
                                required: true,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildDropdownField(
                                "Status",
                                [
                                  'Scheduled',
                                  'Completed',
                                  'Canceled',
                                  'Waiting',
                                  'InProgress',
                                ],
                                _consultationStatus,
                                (val) =>
                                    setState(() => _consultationStatus = val),
                                required: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildCard(_buildDynamicList(_symptomController, _symptoms,
                      "Symptom", "At least one symptom is required")),
                  _buildCard(_buildDynamicList(_diagnosisController, _diagnoses,
                      "Diagnosis", "At least one diagnosis is required")),
                  _buildCard(TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: AppFormStyles.inputDecoration("Enter notes"),
                  )),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SecondaryButton(
                        text: "Back",
                        onPressed: widget.onBack,
                      ),
                      const SizedBox(width: 16),
                      PrimaryButton(
                        fullWidth: false,
                        text: "Next",
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            if (_symptoms.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Please add at least one symptom")),
                              );
                              return;
                            }
                            if (_diagnoses.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Please add at least one diagnosis")),
                              );
                              return;
                            }
                            if (_startTime == null || _endTime == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Please complete the consultation time")),
                              );
                              return;
                            }
                            widget.onNext();
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
