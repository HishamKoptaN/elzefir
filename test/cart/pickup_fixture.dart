/// موعد استلام صالح دائماً (غداً 14:30) حتى لا يمر عليه حارس الموعد.
DateTime futurePickup() {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day,
    14,
    30,
  ).add(const Duration(days: 1));
}
