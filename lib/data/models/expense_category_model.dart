import 'package:flutter/material.dart';

class ExpenseCategoryModel {
  final String id;
  final String name;
  final String? iconName;
  final int colorHex;
  final bool isCustom;
  final String createdAt;

  ExpenseCategoryModel({
    required this.id,
    required this.name,
    this.iconName,
    this.colorHex = 0xFF2563EB,
    this.isCustom = false,
    required this.createdAt,
  });

  Color get color => Color(colorHex);

  IconData get iconData {
    switch (iconName) {
      case 'build_outlined':
        return Icons.build_outlined;
      case 'handyman_outlined':
        return Icons.handyman_outlined;
      case 'verified_user_outlined':
        return Icons.verified_user_outlined;
      case 'badge_outlined':
        return Icons.badge_outlined;
      case 'receipt_long_outlined':
        return Icons.receipt_long_outlined;
      case 'local_parking_outlined':
        return Icons.local_parking_outlined;
      case 'toll_outlined':
        return Icons.toll_outlined;
      case 'local_car_wash_outlined':
        return Icons.local_car_wash_outlined;
      case 'auto_awesome_outlined':
        return Icons.auto_awesome_outlined;
      case 'tire_repair_outlined':
        return Icons.tire_repair_outlined;
      case 'battery_charging_full_outlined':
        return Icons.battery_charging_full_outlined;
      case 'dashboard_customize_outlined':
        return Icons.dashboard_customize_outlined;
      case 'account_balance_outlined':
        return Icons.account_balance_outlined;
      case 'assignment_outlined':
        return Icons.assignment_outlined;
      case 'fact_check_outlined':
        return Icons.fact_check_outlined;
      case 'support_agent_outlined':
        return Icons.support_agent_outlined;
      case 'warning_amber_outlined':
        return Icons.warning_amber_outlined;
      case 'more_horiz_outlined':
      default:
        return Icons.category_outlined;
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

  factory ExpenseCategoryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseCategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconName: map['icon_name'] as String?,
      colorHex: (map['color_hex'] as num?)?.toInt() ?? 0xFF2563EB,
      isCustom: (map['is_custom'] as int?) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  ExpenseCategoryModel copyWith({
    String? id,
    String? name,
    String? iconName,
    int? colorHex,
    bool? isCustom,
    String? createdAt,
  }) {
    return ExpenseCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
