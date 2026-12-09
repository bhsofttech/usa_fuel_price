import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ActivityTimelineItemModel {
  final String id;
  final String vehicleId;
  final String activityType; // Fuel, Expense, Maintenance, Repair, Tire Rotation, Tire Replacement, Battery, Inspection, Note
  final String date;
  final double? odometer;
  final String title;
  final String subtitle;
  final double? cost;
  final String? route;
  final dynamic routeArgs;

  const ActivityTimelineItemModel({
    required this.id,
    required this.vehicleId,
    required this.activityType,
    required this.date,
    this.odometer,
    required this.title,
    required this.subtitle,
    this.cost,
    this.route,
    this.routeArgs,
  });

  IconData get icon {
    switch (activityType) {
      case 'Fuel':
        return Icons.local_gas_station_rounded;
      case 'Maintenance':
        return Icons.build_circle_rounded;
      case 'Repair':
        return Icons.handyman_rounded;
      case 'Tire Rotation':
        return Icons.rotate_right_rounded;
      case 'Tire Replacement':
        return Icons.tire_repair_rounded;
      case 'Battery':
        return Icons.battery_charging_full_rounded;
      case 'Inspection':
        return Icons.fact_check_rounded;
      case 'Note':
        return Icons.note_alt_rounded;
      case 'Insurance':
        return Icons.verified_user_rounded;
      case 'Registration':
      case 'Document':
        return Icons.folder_copy_rounded;
      case 'Loan':
      case 'Lease':
        return Icons.account_balance_rounded;
      case 'Part':
        return Icons.settings_input_component_rounded;
      case 'Warranty':
        return Icons.gpp_good_rounded;
      case 'Official Inspection':
        return Icons.verified_rounded;
      case 'Roadside':
      case 'Accident':
        return Icons.warning_amber_rounded;
      case 'Trip':
        return Icons.route_rounded;
      case 'Parking':
        return Icons.local_parking_rounded;
      case 'Valuation':
      case 'Resale':
        return Icons.trending_up_rounded;
      case 'Expense':
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color get color {
    switch (activityType) {
      case 'Fuel':
        return AppColors.accent;
      case 'Maintenance':
        return AppColors.primary;
      case 'Repair':
      case 'Accident':
        return AppColors.danger;
      case 'Tire Rotation':
      case 'Tire Replacement':
        return const Color(0xFFF97316); // Orange
      case 'Battery':
      case 'Roadside':
        return const Color(0xFFEAB308); // Amber
      case 'Inspection':
      case 'Official Inspection':
      case 'Warranty':
        return AppColors.success;
      case 'Note':
      case 'Insurance':
        return const Color(0xFF8B5CF6); // Purple
      case 'Registration':
      case 'Document':
      case 'Loan':
      case 'Lease':
      case 'Part':
      case 'Trip':
      case 'Parking':
        return AppColors.info;
      case 'Valuation':
      case 'Resale':
        return AppColors.success;
      case 'Expense':
      default:
        return AppColors.textSecondary;
    }
  }
}
