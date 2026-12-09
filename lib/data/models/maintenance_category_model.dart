import 'package:flutter/material.dart';

class MaintenanceCategoryModel {
  final String id;
  final String name;
  final String? description;
  final String? iconName;
  final int colorHex;
  final bool isCustom;
  final String createdAt;

  MaintenanceCategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.iconName,
    this.colorHex = 0xFF2563EB,
    this.isCustom = false,
    required this.createdAt,
  });

  Color get color => Color(colorHex);
  IconData get icon => iconData;

  IconData get iconData {
    switch (iconName) {
      case 'oil_barrel_outlined':
        return Icons.oil_barrel_outlined;
      case 'filter_alt_outlined':
        return Icons.filter_alt_outlined;
      case 'air_outlined':
        return Icons.air_outlined;
      case 'filter_drama_outlined':
        return Icons.filter_drama_outlined;
      case 'album_outlined':
        return Icons.album_outlined;
      case 'layers_outlined':
        return Icons.layers_outlined;
      case 'water_drop_outlined':
        return Icons.water_drop_outlined;
      case 'severe_cold_outlined':
        return Icons.severe_cold_outlined;
      case 'swap_horiz_outlined':
        return Icons.swap_horiz_outlined;
      case 'bolt_outlined':
        return Icons.bolt_outlined;
      case 'battery_charging_full_outlined':
        return Icons.battery_charging_full_outlined;
      case 'rotate_right_outlined':
        return Icons.rotate_right_outlined;
      case 'compass_calibration_outlined':
        return Icons.compass_calibration_outlined;
      case 'height_outlined':
        return Icons.height_outlined;
      case 'ac_unit_outlined':
        return Icons.ac_unit_outlined;
      case 'speed_outlined':
        return Icons.speed_outlined;
      case 'fact_check_outlined':
        return Icons.fact_check_outlined;
      case 'build_outlined':
      default:
        return Icons.build_outlined;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': iconName,
      'color_hex': colorHex,
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory MaintenanceCategoryModel.fromMap(Map<String, dynamic> map) {
    return MaintenanceCategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      iconName: map['icon_name'] as String?,
      colorHex: (map['color_hex'] as num?)?.toInt() ?? 0xFF2563EB,
      isCustom: (map['is_custom'] as int?) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  MaintenanceCategoryModel copyWith({
    String? id,
    String? name,
    String? description,
    String? iconName,
    int? colorHex,
    bool? isCustom,
    String? createdAt,
  }) {
    return MaintenanceCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
