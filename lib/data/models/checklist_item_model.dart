class ChecklistItemModel {
  final String id;
  final String checklistId;
  final String sectionName;
  final String itemName;
  final String status; // Good, Needs Attention, Critical, Not Checked, Not Applicable
  final String? notes;
  final String? photoPath;
  final String createdAt;

  const ChecklistItemModel({
    required this.id,
    required this.checklistId,
    required this.sectionName,
    required this.itemName,
    this.status = 'Good',
    this.notes,
    this.photoPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'section_name': sectionName,
      'item_name': itemName,
      'status': status,
      'notes': notes,
      'photo_path': photoPath,
      'created_at': createdAt,
    };
  }

  factory ChecklistItemModel.fromMap(Map<String, dynamic> map) {
    return ChecklistItemModel(
      id: map['id'] as String,
      checklistId: map['checklist_id'] as String,
      sectionName: map['section_name'] as String,
      itemName: map['item_name'] as String,
      status: (map['status'] as String?) ?? 'Good',
      notes: map['notes'] as String?,
      photoPath: map['photo_path'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  ChecklistItemModel copyWith({
    String? id,
    String? checklistId,
    String? sectionName,
    String? itemName,
    String? status,
    String? notes,
    String? photoPath,
    String? createdAt,
  }) {
    return ChecklistItemModel(
      id: id ?? this.id,
      checklistId: checklistId ?? this.checklistId,
      sectionName: sectionName ?? this.sectionName,
      itemName: itemName ?? this.itemName,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
