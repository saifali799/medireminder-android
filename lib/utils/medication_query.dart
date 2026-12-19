import '../models/medication.dart';

enum MedicationSortOption {
  timeAsc,
  nameAsc,
  activeFirst,
}

List<Medication> queryMedications({
  required List<Medication> items,
  String searchText = '',
  bool onlyActive = false,
  MedicationSortOption sortBy = MedicationSortOption.timeAsc,
}) {
  final needle = searchText.trim().toLowerCase();

  final filtered = items.where((med) {
    if (onlyActive && !med.isActive) return false;
    if (needle.isEmpty) return true;
    return med.name.toLowerCase().contains(needle) ||
        med.dosage.toLowerCase().contains(needle) ||
        med.frequency.toLowerCase().contains(needle);
  }).toList();

  switch (sortBy) {
    case MedicationSortOption.timeAsc:
      filtered.sort((a, b) => a.timeMinutes.compareTo(b.timeMinutes));
    case MedicationSortOption.nameAsc:
      filtered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    case MedicationSortOption.activeFirst:
      filtered.sort((a, b) {
        if (a.isActive == b.isActive) {
          return a.timeMinutes.compareTo(b.timeMinutes);
        }
        return a.isActive ? -1 : 1;
      });
  }

  return filtered;
}