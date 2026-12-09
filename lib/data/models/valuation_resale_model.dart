class VehicleValuationModel {
  final String id;
  final String vehicleId;
  final String valuationDate;
  final double purchasePrice;
  final double estimatedMarketValue;
  final String valuationSource;
  final String? attachmentPath;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleValuationModel({
    required this.id,
    required this.vehicleId,
    required this.valuationDate,
    required this.purchasePrice,
    required this.estimatedMarketValue,
    required this.valuationSource,
    this.attachmentPath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get depreciationAmount => (purchasePrice - estimatedMarketValue);
  double get depreciationPercent => purchasePrice > 0 ? (depreciationAmount / purchasePrice) * 100 : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'valuation_date': valuationDate,
      'purchase_price': purchasePrice,
      'estimated_market_value': estimatedMarketValue,
      'valuation_source': valuationSource,
      'attachment_path': attachmentPath,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleValuationModel.fromMap(Map<String, dynamic> map) {
    return VehicleValuationModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      valuationDate: map['valuation_date'] as String,
      purchasePrice: (map['purchase_price'] as num?)?.toDouble() ?? 0.0,
      estimatedMarketValue: (map['estimated_market_value'] as num).toDouble(),
      valuationSource: map['valuation_source'] as String,
      attachmentPath: map['attachment_path'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class VehicleResaleModel {
  final String id;
  final String vehicleId;
  final String resaleStatus; // Not For Sale, Preparing For Sale, Listed For Sale, Negotiation, Sold, Cancelled
  final double? askingPrice;
  final double? expectedSellingPrice;
  final double? actualSellingPrice;
  final String? listingDate;
  final String? sellingDate;
  final String? buyerInfo;
  final String? sellingLocation;
  final double sellingExpenses;
  final double? outstandingLoanBalance;
  final String? documentPath;
  final String? photoPath;
  final String? expenseId;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  const VehicleResaleModel({
    required this.id,
    required this.vehicleId,
    this.resaleStatus = 'Not For Sale',
    this.askingPrice,
    this.expectedSellingPrice,
    this.actualSellingPrice,
    this.listingDate,
    this.sellingDate,
    this.buyerInfo,
    this.sellingLocation,
    this.sellingExpenses = 0.0,
    this.outstandingLoanBalance,
    this.documentPath,
    this.photoPath,
    this.expenseId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double get estimatedNetProceeds {
    final price = actualSellingPrice ?? expectedSellingPrice ?? askingPrice ?? 0.0;
    return price - sellingExpenses - (outstandingLoanBalance ?? 0.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'resale_status': resaleStatus,
      'asking_price': askingPrice,
      'expected_selling_price': expectedSellingPrice,
      'actual_selling_price': actualSellingPrice,
      'listing_date': listingDate,
      'selling_date': sellingDate,
      'buyer_info': buyerInfo,
      'selling_location': sellingLocation,
      'selling_expenses': sellingExpenses,
      'outstanding_loan_balance': outstandingLoanBalance,
      'document_path': documentPath,
      'photo_path': photoPath,
      'expense_id': expenseId,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory VehicleResaleModel.fromMap(Map<String, dynamic> map) {
    return VehicleResaleModel(
      id: map['id'] as String,
      vehicleId: map['vehicle_id'] as String,
      resaleStatus: (map['resale_status'] as String?) ?? 'Not For Sale',
      askingPrice: (map['asking_price'] as num?)?.toDouble(),
      expectedSellingPrice: (map['expected_selling_price'] as num?)?.toDouble(),
      actualSellingPrice: (map['actual_selling_price'] as num?)?.toDouble(),
      listingDate: map['listing_date'] as String?,
      sellingDate: map['selling_date'] as String?,
      buyerInfo: map['buyer_info'] as String?,
      sellingLocation: map['selling_location'] as String?,
      sellingExpenses: (map['selling_expenses'] as num?)?.toDouble() ?? 0.0,
      outstandingLoanBalance: (map['outstanding_loan_balance'] as num?)?.toDouble(),
      documentPath: map['document_path'] as String?,
      photoPath: map['photo_path'] as String?,
      expenseId: map['expense_id'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
