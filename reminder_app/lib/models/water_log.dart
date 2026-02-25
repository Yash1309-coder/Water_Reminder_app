import 'package:uuid/uuid.dart';

class WaterLog {
  final String id;
  final String name;
  final int amountMl;
  final DateTime timestamp;
  final String type; // 'water', 'coffee', 'tea', 'juice', 'other'

  WaterLog({
    String? id,
    required this.name,
    required this.amountMl,
    DateTime? timestamp,
    this.type = 'water',
  }) : id = id ?? const Uuid().v4(),
       timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amountMl': amountMl,
    'timestamp': timestamp.toIso8601String(),
    'type': type,
  };

  factory WaterLog.fromJson(Map<String, dynamic> json) => WaterLog(
    id: json['id'],
    name: json['name'] ?? 'Water',
    amountMl: json['amountMl'] ?? 0,
    timestamp: DateTime.parse(json['timestamp']),
    type: json['type'] ?? 'water',
  );

  static String iconForType(String type) {
    switch (type) {
      case 'coffee':
        return '☕';
      case 'tea':
        return '🍵';
      case 'juice':
        return '🧃';
      default:
        return '💧';
    }
  }
}
