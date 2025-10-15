// lib/models/stat.dart
/// Modelo simple para representar una estadística (etiqueta + valor)
class Stat {
  final String label;
  final int value;

  Stat({required this.label, required this.value});

  factory Stat.fromJson(Map<String, dynamic> json) {
    return Stat(
      label: json['label'] as String,
      value: (json['value'] as num).toInt(),
    );
  }
}
