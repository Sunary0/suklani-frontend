/// Helper aman untuk menangani dropdown & mode debug

bool kDebugDropdown = true;

/// Fungsi umum yang aman untuk menangani value dropdown.
/// Tidak akan crash meskipun value tidak ada dalam daftar options.
T? safeDropdownValue<T>(T? value, List<T> options) {
  if (options.isEmpty) {
    if (kDebugDropdown) {
      print("⚠️ [safeDropdownValue] Options kosong, kembalikan null");
    }
    return null;
  }

  if (value == null) {
    return options.first;
  }

  if (value is String) {
    final normalized = value.trim().toLowerCase();
    final match = options.firstWhere(
      (e) => e.toString().trim().toLowerCase() == normalized,
      orElse: () => options.first,
    );
    return match;
  }

  return options.contains(value) ? value : options.first;
}
