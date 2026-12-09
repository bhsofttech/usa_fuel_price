class VehicleNoteModel {
  final String id;
  final String vehicleId;
  final String title;
  final String category; // General, Observations, Performance, Modification / Upgrade, Cosmetic / Detailing, Issue / Strange Noise, Road Trip, Driving Experience, Seasonal Preparation, Parking / Storage, Maintenance Idea, Fuel Experiment, Other
  final String noteDate;
  final double? odometer;
  final String description;
  final String? photoPaths; // comma-separated or single path
  final String? documentPaths;
  final String? tags;
  final String? additionalNotes;
  final String createdAt;
  final String updatedAt;

  const VehicleNoteModel({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.category,
    required this.noteDate,
    this.odometer,
    required this.description,
    this.photoPaths,
    this.documentPaths,
    this.tags,
    this.additionalNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  List<String> get photoList {
    if (photoPaths == null || photoPaths!.trim().isEmpty) return [];
    return photoPaths!.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  List<String> get tagList {
    if (tags == null || tags!.trim().isEmpty) return [];
    return tags!.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'title': title,
      'category': category,
      'note_date': noteDate,
      'odometer': odometer,
      'description': description,
      'photo_paths': photoPaths,
      'document_paths': documentPaths,
      'tags': tags,
      'additional_notes': additionalNotes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleNoteModel.fromMap(Map<String, dynamic> map) {
    return VehicleNoteModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      noteDate: map['note_date'] as String,
      odometer: (map['odometer'] as num?)?.toDouble(),
      description: map['description'] as String,
      photoPaths: map['photo_paths'] as String?,
      documentPaths: map['document_paths'] as String?,
      tags: map['tags'] as String?,
      additionalNotes: map['additional_notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  static const _unset = Object();

  VehicleNoteModel copyWith({
    String? id,
    String? vehicleId,
    String? title,
    String? category,
    String? noteDate,
    Object? odometer = _unset,
    String? description,
    Object? photoPaths = _unset,
    Object? documentPaths = _unset,
    Object? tags = _unset,
    Object? additionalNotes = _unset,
    String? createdAt,
    String? updatedAt,
  }) {
    return VehicleNoteModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      category: category ?? this.category,
      noteDate: noteDate ?? this.noteDate,
      odometer: identical(odometer, _unset) ? this.odometer : odometer as double?,
      description: description ?? this.description,
      photoPaths: identical(photoPaths, _unset) ? this.photoPaths : photoPaths as String?,
      documentPaths: identical(documentPaths, _unset) ? this.documentPaths : documentPaths as String?,
      tags: identical(tags, _unset) ? this.tags : tags as String?,
      additionalNotes: identical(additionalNotes, _unset) ? this.additionalNotes : additionalNotes as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
