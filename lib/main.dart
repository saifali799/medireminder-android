import 'package:flutter/material.dart';

import 'add_medication_screen.dart';
import 'medicines_screen.dart';
import 'models/medication.dart';
import 'repositories/medication_repository.dart';
import 'schedule_screen.dart';
import 'settings_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediReminder',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9F7),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MedicationRepository _repository = MedicationRepository();

  List<Medication> _medications = [];
  Map<int, String> _todayStatuses = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  String _formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatMinutes(BuildContext context, int minutes) {
    final clamped = minutes.clamp(0, 1439);
    return TimeOfDay(
      hour: clamped ~/ 60,
      minute: clamped % 60,
    ).format(context);
  }

  Future<void> _loadHomeData() async {
    setState(() => _isLoading = true);
    try {
      final todayKey = _formatDateKey(DateTime.now());
      final meds = await _repository.getAllMedications();
      final statuses = await _repository.getDoseStatusesForDate(todayKey);
      if (!mounted) return;
      setState(() {
        _medications = meds;
        _todayStatuses = statuses;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openAndRefresh(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) {
      await _loadHomeData();
    }
  }

  Medication? _nextMedication() {
    final active = _medications.where((m) => m.isActive).toList();
    if (active.isEmpty) return null;

    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;

    active.sort((a, b) => a.timeMinutes.compareTo(b.timeMinutes));
    for (final med in active) {
      if (med.timeMinutes >= nowMinutes) {
        return med;
      }
    }
    return active.first;
  }

  @override
  Widget build(BuildContext context) {
    final activeMeds = _medications.where((m) => m.isActive).toList();
    final takenCount = activeMeds
        .where((m) => m.id != null && _todayStatuses[m.id] == 'Taken')
        .length;
    final remainingCount = (activeMeds.length - takenCount).clamp(0, 9999);
    final nextMed = _nextMedication();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MediReminder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadHomeData,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHomeData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Stay healthy and never miss your medication.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 25),

                // Next medication card (from SQLite)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NEXT MEDICATION',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        nextMed != null
                            ? '${nextMed.name} ${nextMed.dosage}'
                            : 'No medications scheduled yet',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (nextMed != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatMinutes(context, nextMed.timeMinutes),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Today's Overview",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    overviewCard(
                      'Taken',
                      '$takenCount',
                      Icons.check_circle_outline,
                      Colors.green,
                    ),
                    const SizedBox(width: 12),
                    overviewCard(
                      'Remaining',
                      '$remainingCount',
                      Icons.medication_outlined,
                      Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const Text(
                  'My Medications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_medications.isEmpty)
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            'No medications in local database yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () =>
                                _openAndRefresh(const AddMedicationScreen()),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Medication'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._medications.map(
                    (med) => medicationTile(
                      med,
                      _formatMinutes(context, med.timeMinutes),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            _openAndRefresh(const ScheduleScreen());
          } else if (index == 2) {
            _openAndRefresh(const AddMedicationScreen());
          } else if (index == 3) {
            _openAndRefresh(const MedicinesScreen());
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_outlined),
            label: 'Medicines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget overviewCard(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget medicationTile(Medication med, String formattedTime) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: const Icon(Icons.medication, color: Colors.green),
        ),
        title: Text(
          med.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${med.dosage} - $formattedTime'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openAndRefresh(
          AddMedicationScreen(existingMedication: med),
        ),
      ),
    );
  }
}