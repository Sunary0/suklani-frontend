import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../helpers/safe_dropdown_helper.dart';

class SafeDropdownFormField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> options;
  final ValueChanged<T?> onChanged;
  final String Function(T value)? itemLabelBuilder;
  final String? Function(T?)? validator;
  final String? debugText;

  const SafeDropdownFormField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.itemLabelBuilder,
    this.validator,
    this.debugText,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ Jika options kosong, cegah Dropdown crash
    if (options.isEmpty) {
      if (kDebugMode && debugText != null) {
        print("⚠️ [$debugText] Options kosong untuk $label");
      }
      return Text("Tidak ada pilihan untuk $label");
    }

    // ✅ Amankan value agar pasti cocok di dropdown
    final safeValue = safeDropdownValue(value, options);

    if (kDebugMode && debugText != null) {
      print("🧩 [$debugText] safeValue: $safeValue | options: $options");
    }

    return DropdownButtonFormField<T>(
      value: safeValue,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: options.map((e) {
        final text = itemLabelBuilder != null ? itemLabelBuilder!(e) : e.toString();
        return DropdownMenuItem<T>(
          value: e,
          child: Text(text),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator ??
          (val) => val == null ? 'Pilih $label terlebih dahulu' : null,
    );
  }
}
