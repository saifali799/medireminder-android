import 'package:flutter/material.dart';

import 'add_medication_screen.dart';
import 'models/medication.dart';
import 'repositories/medication_repository.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  final MedicationRepository _repository = MedicationRepository();

  List<Medication> _medications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  String _formatMinutes(BuildContext context, int minutes) {
    final clamped = minutes.clamp(0, 1439);
    return TimeOfDay(
      hour: clamped ~/ 60,
      minute: clamped % 60,
    ).format(context);
  }

  Future<void> _loadMedications() async {
    setState(() => _isLoading = true);
    try {
      final meds = await _repository.getAllMedications();
      if (!mounted) return;
      setState(() => _medications = meds);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openAddOrEdit({Medication? existing}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(existingMedication: existing),
      ),
    );
    if (saved == true && mounted) {
      await _loadMedications();
    }
  }

  Future<void> _confirmAndDelete(Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medication?'),
        content: Text(
          'Remove "${med.name}" (${med.dosage}) from your local database?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || med.id == null) return;

    await _repository.deleteMedication(med.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted ${med.name}.')),
    );
    await _loadMedications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'All Medications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddOrEdit(),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMedications,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _medications.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: const [
                      SizedBox(height: 80),
                      Center(
                        child: Text(
                          'No saved medications yet. Tap + to add one.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _medications.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 15),
                          child: Text(
                            'Your Saved Medications',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      }
                      final med = _medications[index - 1];
                      return medicationManagementCard(context, med);
                    },
                  ),
      ),
    );
  }

  Widget medicationManagementCard(BuildContext context, Medication med) {
    final formattedTime = _formatMinutes(context, med.timeMinutes);
    final details = '${med.frequency} • $formattedTime';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: const Icon(Icons.medication, color: Colors.green),
        ),
        title: Text(
          med.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Dosage: ${med.dosage}',
              style: const TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text(
              details,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'Edit') {
              _openAddOrEdit(existing: med);
            } else if (value == 'Delete') {
              _confirmAndDelete(med);
            }
          },
          itemBuilder: (BuildContext context) => const [
            PopupMenuItem(value: 'Edit', child: Text('Edit')),
            PopupMenuItem(value: 'Delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}