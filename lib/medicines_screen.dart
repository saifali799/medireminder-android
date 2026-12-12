import 'package:flutter/material.dart';

class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Your Saved Medications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 15),

          // Sample medication items (will be loaded from SQLite later)
          medicationManagementCard(
            context,
            'Vitamin D',
            '1000 IU',
            'Once daily • 08:00 AM',
            Icons.medication,
          ),
          medicationManagementCard(
            context,
            'Paracetamol',
            '500 mg',
            'Twice daily • 09:00 AM',
            Icons.medication,
          ),
          medicationManagementCard(
            context,
            'Vitamin C',
            '500 mg',
            'Once daily • 08:00 PM',
            Icons.medication,
          ),
        ],
      ),
    );
  }

  // Helper widget for medication cards with edit/delete placeholders
  Widget medicationManagementCard(
    BuildContext context,
    String name,
    String dosage,
    String details,
    IconData icon,
  ) {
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
          child: Icon(icon, color: Colors.green),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Dosage: $dosage', style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 2),
            Text(details, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            // Placeholder for edit/delete actions later
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$value selected for $name')),
            );
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(value: 'Edit', child: Text('Edit')),
            const PopupMenuItem(value: 'Delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}