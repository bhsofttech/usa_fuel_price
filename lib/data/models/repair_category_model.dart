import 'package:flutter/material.dart';

class RepairCategoryModel {
  final String id;
  final String name;
  final String? iconName;
  final int colorHex;
  final bool isCustom;
  final String createdAt;

  const RepairCategoryModel({
    required this.id,
    required this.name,
    this.iconName,
    this.colorHex = 4292608550, // default orange/amber
    this.isCustom = false,
    required this.createdAt,
  });

  Color get color => Color(colorHex);

  IconData get icon {
    switch (iconName) {
      case 'car_repair_rounded':
        return Icons.car_repair_rounded;
      case 'handyman_rounded':
        return Icons.handyman_rounded;
      case 'build_rounded':
        return Icons.build_rounded;
      case 'minor_crash_rounded':
        return Icons.minor_crash_rounded;
      case 'electrical_services_rounded':
        return Icons.electrical_services_rounded;
      case 'tire_repair_rounded':
        return Icons.tire_repair_rounded;
      case 'ac_unit_rounded':
        return Icons.ac_unit_rounded;
      case 'oil_barrel_rounded':
        return Icons.oil_barrel_rounded;
      case 'shield_rounded':
        return Icons.shield_rounded;
      case 'battery_alert_rounded':
        return Icons.battery_alert_rounded;
      default:
        return Icons.handyman_rounded;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_name': iconName,
      'color_hex': colorHex,
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory RepairCategoryModel.fromMap(Map<String, dynamic> map) {
    return RepairCategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconName: map['icon_name'] as String?,
      colorHex: (map['color_hex'] as int?) ?? 4292608550,
      isCustom: (map['is_custom'] as int?) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  RepairCategoryModel copyWith({
    String? id,
    String? name,
    String? iconName,
    int? colorHex,
    bool? isCustom,
    String? createdAt,
  }) {
    return RepairCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
