class VehicleConditionHistoryModel {
  final String id;
  final String vehicleId;
  final String? checklistId;
  final String itemName;
  final String sectionName;
  final String? previousStatus;
  final String currentStatus;
  final String priority;
  final String recordedDate;
  final double? odometer;
  final String? linkedRepairId;
  final String? linkedMaintenanceId;
  final String? notes;
  final String createdAt;

  const VehicleConditionHistoryModel({
    required this.id,
    required this.vehicleId,
    this.checklistId,
    required this.itemName,
    required this.sectionName,
    this.previousStatus,
    required this.currentStatus,
    this.priority = 'Medium',
    required this.recordedDate,
    this.odometer,
    this.linkedRepairId,
    this.linkedMaintenanceId,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'checklist_id': checklistId,
      'item_name': itemName,
      'section_name': sectionName,
      'previous_status': previousStatus,
      'current_status': currentStatus,
      'priority': priority,
      'recorded_date': recordedDate,
      'odometer': odometer,
      'linked_repair_id': linkedRepairId,
      'linked_maintenance_id': linkedMaintenanceId,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory VehicleConditionHistoryModel.fromMap(Map<String, dynamic> map) {
    return VehicleConditionHistoryModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      checklistId: map['checklist_id'] as String?,
      itemName: map['item_name'] as String,
      sectionName: map['section_name'] as String,
      previousStatus: map['previous_status'] as String?,
      currentStatus: map['current_status'] as String,
      priority: (map['priority'] as String?) ?? 'Medium',
      recordedDate: map['recorded_date'] as String,
      odometer: (map['odometer'] as num?)?.toDouble(),
      linkedRepairId: map['linked_repair_id'] as String?,
      linkedMaintenanceId: map['linked_maintenance_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
