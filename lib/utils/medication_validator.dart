class MedicationValidator {
  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Medication name is required.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    if (trimmed.length > 80) return 'Name must be 80 characters or fewer.';
    return null;
  }

  static String? validateDosage(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Dosage is required (e.g., 500 mg, 1 tablet).';
    if (trimmed.length > 40) return 'Dosage must be 40 characters or fewer.';
    return null;
  }

  static String? validateFrequency(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please select a frequency.';
    return null;
  }

  static String? validateTimeMinutes(int? minutes) {
    if (minutes == null || minutes < 0 || minutes > 1439) {
      return 'Pick a valid time of day.';
    }
    return null;
  }
}