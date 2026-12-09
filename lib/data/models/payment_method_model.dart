import 'package:flutter/material.dart';

class PaymentMethodModel {
  final String id;
  final String name;
  final String? iconName;
  final bool isDefault;
  final bool isCustom;
  final String createdAt;

  PaymentMethodModel({
    required this.id,
    required this.name,
    this.iconName,
    this.isDefault = false,
    this.isCustom = false,
    required this.createdAt,
  });

  IconData get iconData {
    switch (iconName) {
      case 'payments_outlined':
        return Icons.payments_outlined;
      case 'credit_card_outlined':
        return Icons.credit_card_outlined;
      case 'account_balance_outlined':
        return Icons.account_balance_outlined;
      case 'account_balance_wallet_outlined':
        return Icons.account_balance_wallet_outlined;
      case 'payment_outlined':
      default:
        return Icons.payment_outlined;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_name': iconName,
      'is_default': isDefault ? 1 : 0,
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map) {
    return PaymentMethodModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconName: map['icon_name'] as String?,
      isDefault: (map['is_default'] as int?) == 1,
      isCustom: (map['is_custom'] as int?) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  PaymentMethodModel copyWith({
    String? id,
    String? name,
    String? iconName,
    bool? isDefault,
    bool? isCustom,
    String? createdAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      isDefault: isDefault ?? this.isDefault,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
