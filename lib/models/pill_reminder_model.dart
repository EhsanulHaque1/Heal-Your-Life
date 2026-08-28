import 'package:uuid/uuid.dart';

class PillReminder {
  String id;
  String medicineName;
  int consumptionCount;
  bool isMorning;
  bool isAfternoon;
  bool isNight;

  PillReminder({
    String? id,
    required this.medicineName,
    required this.consumptionCount,
    this.isMorning = false,
    this.isAfternoon = false,
    this.isNight = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicineName': medicineName,
      'consumptionCount': consumptionCount,
      'isMorning': isMorning,
      'isNight': isNight,
      'isAfternoon': isAfternoon,
    };
  }

  factory PillReminder.fromMap(Map<String, dynamic> map) {
    return PillReminder(
      id: map['id'],
      medicineName: map['medicineName'],
      consumptionCount: map['consumptionCount'],
      isMorning: map['isMorning'] ?? false,
      isAfternoon: map['isAfternoon'] ?? false,
      isNight: map['isNight'] ?? false,
    );
  }
}