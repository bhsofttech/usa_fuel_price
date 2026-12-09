import 'checklist_item_model.dart';

class VehicleChecklistModel {
  final String id;
  final String vehicleId;
  final String title;
  final String inspectionDate;
  final double odometer;
  final String inspectionType; // Daily, Weekly, Monthly, Pre-Trip, Post-Trip, Seasonal, Custom
  final String overallCondition; // Excellent, Good, Fair, Needs Attention, Critical
  final String? overallNotes;
  final String status; // Completed, In Progress
  final String createdAt;
  final String updatedAt;
  final List<ChecklistItemModel> items;

  const VehicleChecklistModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.inspectionDate,
    required this.odometer,
    required this.inspectionType,
    required this.overallCondition,
    this.overallNotes,
    this.status = 'Completed',
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  // Calculate issue counts
  int get criticalCount => items.where((i) => i.status == 'Critical').length;
  int get attentionCount => items.where((i) => i.status == 'Needs Attention').length;
  int get goodCount => items.where((i) => i.status == 'Good').length;
  int get totalIssues => criticalCount + attentionCount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'inspection_date': inspectionDate,
      'odometer': odometer,
      'inspection_type': inspectionType,
      'overall_condition': overallCondition,
      'overall_notes': overallNotes,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleChecklistModel.fromMap(Map<String, dynamic> map, {List<ChecklistItemModel> items = const []}) {
    return VehicleChecklistModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      inspectionDate: map['inspection_date'] as String,
      odometer: (map['odometer'] as num).toDouble(),
      inspectionType: map['inspection_type'] as String,
      overallCondition: map['overall_condition'] as String,
      overallNotes: map['overall_notes'] as String?,
      status: (map['status'] as String?) ?? 'Completed',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      items: items,
    );
  }

  VehicleChecklistModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? inspectionDate,
    double? odometer,
    String? inspectionType,
    String? overallCondition,
    String? overallNotes,
    String? status,
    String? createdAt,
    String? updatedAt,
    List<ChecklistItemModel>? items,
  }) {
    return VehicleChecklistModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      inspectionDate: inspectionDate ?? this.inspectionDate,
      odometer: odometer ?? this.odometer,
      inspectionType: inspectionType ?? this.inspectionType,
      overallCondition: overallCondition ?? this.overallCondition,
      overallNotes: overallNotes ?? this.overallNotes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }
}
