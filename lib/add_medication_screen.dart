import 'package:flutter/material.dart';

import 'models/medication.dart';
import 'repositories/medication_repository.dart';

class AddMedicationScreen extends StatefulWidget {
  final Medication? existingMedication;
  final MedicationRepository? repository;

  const AddMedicationScreen({
    super.key,
    this.existingMedication,
    this.repository,
  });

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final MedicationRepository _repository;

  late String _frequency;
  late TimeOfDay _selectedTime;
  late DateTime _startDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMedication != null;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MedicationRepository();

    final existing = widget.existingMedication;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _dosageController = TextEditingController(text: existing?.dosage ?? '');
    _frequency = existing?.frequency ?? 'Once daily';

    if (existing != null) {
      final totalMinutes = existing.timeMinutes.clamp(0, 1439);
      _selectedTime = TimeOfDay(
        hour: totalMinutes ~/ 60,
        minute: totalMinutes % 60,
      );
      _startDate = DateTime.fromMillisecondsSinceEpoch(existing.startDateEpoch);
    } else {
      _selectedTime = const TimeOfDay(hour: 9, minute: 0);
      _startDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _saveMedication() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final startOfDay = DateTime(
      _startDate.year,
      _startDate.month,
      _startDate.day,
    );

    final medication = Medication(
      id: widget.existingMedication?.id,
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      frequency: _frequency,
      timeMinutes: _selectedTime.hour * 60 + _selectedTime.minute,
      startDateEpoch: startOfDay.millisecondsSinceEpoch,
      isActive: widget.existingMedication?.isActive ?? true,
    );

    try {
      if (_isEditing) {
        await _repository.updateMedication(medication);
      } else {
        await _repository.insertMedication(medication);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Medication updated in local database.'
                : 'Medication saved to local database.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save medication: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate =
        '${_startDate.day}/${_startDate.month}/${_startDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Medication' : 'Add Medication',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Medicine' : 'Add New Medicine',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your medication details below.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 25),
              _buildLabel('Medicine Name'),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                  'e.g. Paracetamol',
                  Icons.medication_outlined,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Please enter medicine name';
                  if (trimmed.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  if (trimmed.length > 80) {
                    return 'Name must be 80 characters or fewer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Dosage'),
              TextFormField(
                controller: _dosageController,
                decoration: _inputDecoration(
                  'e.g. 500 mg',
                  Icons.scale_outlined,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Please enter dosage';
                  if (trimmed.length > 40) {
                    return 'Dosage must be 40 characters or fewer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Frequency'),
              DropdownButtonFormField<String>(
                initialValue: _frequency,
                decoration: _inputDecoration(
                  'Select frequency',
                  Icons.repeat,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Once daily',
                    child: Text('Once daily'),
                  ),
                  DropdownMenuItem(
                    value: 'Twice daily',
                    child: Text('Twice daily'),
                  ),
                  DropdownMenuItem(
                    value: 'Three times daily',
                    child: Text('Three times daily'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _frequency = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Medication Time'),
              InkWell(
                onTap: _selectTime,
                child: InputDecorator(
                  decoration: _inputDecoration(
                    'Select time',
                    Icons.access_time,
                  ),
                  child: Text(
                    _selectedTime.format(context),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildLabel('Start Date'),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: _inputDecoration(
                    'Select start date',
                    Icons.calendar_today,
                  ),
                  child: Text(formattedDate),
                ),
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveMedication,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_isEditing ? 'Update Medication' : 'Save Medication'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: Colors.green.shade700,
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.green.shade700,
          width: 1.5,
        ),
      ),
    );
  }
}
