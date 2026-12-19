class Medication {
  final int? id;
  final String name;
  final String dosage;
  final String frequency;
  final int timeMinutes; // minutes since midnight (e.g., 540 = 09:00 AM)
  final int startDateEpoch; // millisecondsSinceEpoch
  final bool isActive;

  const Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.timeMinutes,
    required this.startDateEpoch,
    this.isActive = true,
  });

  Medication copyWith({
    int? id,
    String? name,
    String? dosage,
    String? frequency,
    int? timeMinutes,
    int? startDateEpoch,
    bool? isActive,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      timeMinutes: timeMinutes ?? this.timeMinutes,
      startDateEpoch: startDateEpoch ?? this.startDateEpoch,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'time_minutes': timeMinutes,
      'start_date_epoch': startDateEpoch,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Medication.fromMap(Map<String, Object?> map) {
    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      frequency: map['frequency'] as String,
      timeMinutes: map['time_minutes'] as int,
      startDateEpoch: map['start_date_epoch'] as int,
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }
}