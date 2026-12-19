import 'package:flutter/material.dart';
import '../models/medication.dart';

Future<bool> confirmDeleteMedication(
  BuildContext context,
  Medication medication,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete Medication?'),
      content: Text(
        'Remove "${medication.name}" (${medication.dosage}) from your local database?',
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
  return result ?? false;
}