
import 'package:flutter/material.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  State<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _dosageController =
      TextEditingController();

  String _frequency = 'Once daily';

  TimeOfDay _selectedTime = const TimeOfDay(
    hour: 9,
    minute: 0,
  );

  DateTime _startDate = DateTime.now();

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

  void _saveMedication() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Medication form completed! Database saving will be added later.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate =
        '${_startDate.day}/${_startDate.month}/${_startDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Medication',
          style: TextStyle(fontWeight: FontWeight.bold),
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

              const Text(
                'Add New Medicine',
                style: TextStyle(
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
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter medicine name';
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
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter dosage';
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
                  onPressed: _saveMedication,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text(
                    'Save Medication',
                    style: TextStyle(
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
