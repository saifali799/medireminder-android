import 'package:flutter/material.dart';

import 'models/medication.dart';
import 'repositories/medication_repository.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final MedicationRepository _repository = MedicationRepository();

  late DateTime selectedDate;
  final DateTime today = DateTime.now();

  List<Medication> _medications = [];
  Map<int, String> _statuses = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime(today.year, today.month, today.day);
    _loadSchedule();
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

  Future<void> _loadSchedule() async {
    setState(() => _isLoading = true);
    try {
      final dateKey = _formatDateKey(selectedDate);
      final meds = await _repository.getAllMedications();
      final statuses = await _repository.getDoseStatusesForDate(dateKey);
      if (!mounted) return;
      setState(() {
        _medications = meds.where((m) => m.isActive).toList();
        _statuses = statuses;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleDoseStatus(Medication med) async {
    if (med.id == null) return;
    final current = _statuses[med.id!] ?? 'Pending';
    final nextStatus = current == 'Taken' ? 'Pending' : 'Taken';
    final dateKey = _formatDateKey(selectedDate);

    await _repository.setDoseStatus(
      medicationId: med.id!,
      scheduledDate: dateKey,
      status: nextStatus,
      takenAtEpoch: nextStatus == 'Taken'
          ? DateTime.now().millisecondsSinceEpoch
          : null,
    );

    if (!mounted) return;
    setState(() {
      _statuses[med.id!] = nextStatus;
    });
  }

  String getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];
    return months[month - 1];
  }

  String getWeekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  Widget buildDateSelector() {
    final startDate = DateTime(today.year, today.month, today.day);

    return SizedBox(
      height: 95,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        itemBuilder: (context, index) {
          final date = startDate.add(Duration(days: index));
          final isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;

          return GestureDetector(
            onTap: () async {
              setState(() => selectedDate = date);
              await _loadSchedule();
            },
            child: Container(
              width: 58,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.green : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected ? Colors.green : Colors.grey.shade200,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    getWeekdayName(date.weekday),
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildMedicationCard(Medication med) {
    final status = med.id != null ? (_statuses[med.id!] ?? 'Pending') : 'Pending';
    final isTaken = status == 'Taken';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _toggleDoseStatus(med),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: (isTaken ? Colors.green : Colors.orange)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isTaken ? Icons.check_circle : Icons.medication,
                  color: isTaken ? Colors.green : Colors.orange,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      med.dosage,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 15, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(
                          _formatMinutes(context, med.timeMinutes),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Icon(
                    isTaken ? Icons.check_circle : Icons.schedule,
                    color: isTaken ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      color: isTaken ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _medications.length;
    final taken = _medications
        .where((m) => m.id != null && _statuses[m.id!] == 'Taken')
        .length;
    final pending = (total - taken).clamp(0, 9999);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Schedule',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Medication Calendar',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                '${getMonthName(selectedDate.month)} ${selectedDate.year}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
              const SizedBox(height: 20),
              buildDateSelector(),
              const SizedBox(height: 25),
              Text(
                'Schedule for ${selectedDate.day} ${getMonthName(selectedDate.month)}',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _summaryCard('Total', '$total', Colors.blue)),
                  const SizedBox(width: 10),
                  Expanded(child: _summaryCard('Taken', '$taken', Colors.green)),
                  const SizedBox(width: 10),
                  Expanded(child: _summaryCard('Pending', '$pending', Colors.orange)),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                'Scheduled Medications',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_medications.isEmpty)
                const Text(
                  'No medications scheduled for this date.',
                  style: TextStyle(color: Colors.grey),
                )
              else
                ..._medications.map(buildMedicationCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(String title, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}