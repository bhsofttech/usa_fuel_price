class AppConstants {
  AppConstants._();

  static const String appName = 'Car Expense Tracker';
  static const String dbName = 'car_expense_tracker.db';
  static const int dbVersion = 6; // Upgraded for USA localization & feature enhancements

  // Vehicle types from prompt specification
  static const List<String> vehicleTypes = [
    'Sedan',
    'Hatchback',
    'SUV',
    'Pickup Truck',
    'Van',
    'Coupe',
    'Convertible',
    'Motorcycle',
    'Other',
  ];

  // Fuel types (USA-focused, with backward-compatible normalization)
  static const List<String> fuelTypes = [
    'Gasoline',
    'Diesel',
    'Electric',
    'Hybrid',
    'Plug-in Hybrid',
    'Flex Fuel (E85)',
    'Other',
  ];

  static String normalizeFuelType(String? raw) {
    if (raw == null || raw.isEmpty) return fuelTypes.first;
    if (raw == 'Gasoline / Petrol') return 'Gasoline';
    return fuelTypes.contains(raw) ? raw : 'Other';
  }

  // US Fuel Grades / Charging Tiers
  static const List<String> fuelGrades = [
    '87 Regular',
    '89 Midgrade',
    '91/93 Premium',
    'E85 Flex Fuel',
    'Diesel',
    'DC Fast Charge',
    'Level 2 AC',
    'Other',
  ];

  // Common Fuel & EV Charging Station Types
  static const List<String> usFuelStations = [
    'Neighborhood Gas',
    'Highway Fuel Stop',
    'Warehouse Club Fuel',
    'Express Fuel Mart',
    'Fast EV Charger',
    'Truck Stop & Fuel',
    'Independent Station',
  ];

  // US States & DC
  static const List<String> usStates = [
    'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'DC', 'FL',
    'GA', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME',
    'MD', 'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH',
    'NJ', 'NM', 'NY', 'NC', 'ND', 'OH', 'OK', 'OR', 'PA', 'RI',
    'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV', 'WI',
    'WY',
  ];

  static const List<String> titleStatuses = [
    'Clean Title',
    'Lien Held by Lender',
    'Electronic Title',
    'Salvage / Rebuilt',
    'Other',
  ];

  // Transmission types from prompt specification
  static const List<String> transmissionTypes = [
    'Manual',
    'Automatic',
    'CVT',
    'Other',
  ];

  // Ownership types from prompt specification
  static const List<String> ownershipTypes = [
    'Owned',
    'Financed',
    'Leased',
  ];

  // Vehicle status
  static const List<String> vehicleStatuses = [
    'Active',
    'Sold',
    'Archived',
  ];

  // Fuel units (US Gallons first for US drivers, plus kWh for EVs)
  static const List<String> fuelUnits = [
    'US Gallons',
    'kWh',
    'Liters',
    'Imperial Gallons',
  ];

  // Default expense categories from prompt specification
  static const List<Map<String, dynamic>> defaultExpenseCategories = [
    {'name': 'Maintenance', 'icon': 'build_outlined', 'color': 0xFF2563EB},
    {'name': 'Repairs', 'icon': 'handyman_outlined', 'color': 0xFFDC2626},
    {'name': 'Insurance', 'icon': 'verified_user_outlined', 'color': 0xFF7C3AED},
    {'name': 'Registration', 'icon': 'badge_outlined', 'color': 0xFF0D9488},
    {'name': 'Taxes', 'icon': 'receipt_long_outlined', 'color': 0xFFD97706},
    {'name': 'Parking', 'icon': 'local_parking_outlined', 'color': 0xFF4B5563},
    {'name': 'Tolls', 'icon': 'toll_outlined', 'color': 0xFFEA580C},
    {'name': 'Car Wash', 'icon': 'local_car_wash_outlined', 'color': 0xFF0284C7},
    {'name': 'Detailing', 'icon': 'auto_awesome_outlined', 'color': 0xFF06B6D4},
    {'name': 'Tires', 'icon': 'tire_repair_outlined', 'color': 0xFF64748B},
    {'name': 'Battery', 'icon': 'battery_charging_full_outlined', 'color': 0xFFEAB308},
    {'name': 'Accessories', 'icon': 'dashboard_customize_outlined', 'color': 0xFF8B5CF6},
    {'name': 'Loan Payments', 'icon': 'account_balance_outlined', 'color': 0xFF10B981},
    {'name': 'Lease Payments', 'icon': 'assignment_outlined', 'color': 0xFF059669},
    {'name': 'Inspection', 'icon': 'fact_check_outlined', 'color': 0xFF3B82F6},
    {'name': 'Roadside Assistance', 'icon': 'support_agent_outlined', 'color': 0xFFF97316},
    {'name': 'Fines', 'icon': 'warning_amber_outlined', 'color': 0xFFEF4444},
    {'name': 'Other', 'icon': 'more_horiz_outlined', 'color': 0xFF6B7280},
  ];

  // Default payment methods from prompt specification
  static const List<Map<String, dynamic>> defaultPaymentMethods = [
    {'name': 'Cash', 'icon': 'payments_outlined', 'isDefault': true},
    {'name': 'Credit Card', 'icon': 'credit_card_outlined', 'isDefault': false},
    {'name': 'Debit Card', 'icon': 'credit_card_outlined', 'isDefault': false},
    {'name': 'Bank Transfer', 'icon': 'account_balance_outlined', 'isDefault': false},
    {'name': 'Digital Wallet', 'icon': 'account_balance_wallet_outlined', 'isDefault': false},
    {'name': 'Other', 'icon': 'payment_outlined', 'isDefault': false},
  ];

  // ==================== PHASE 2 CONSTANTS ====================

  // Default Service Categories (Module 6)
  static const List<Map<String, dynamic>> defaultServiceCategories = [
    {'name': 'Oil Change', 'icon': 'oil_barrel_outlined', 'color': 0xFF2563EB},
    {'name': 'Oil Filter Replacement', 'icon': 'filter_alt_outlined', 'color': 0xFF3B82F6},
    {'name': 'Air Filter Replacement', 'icon': 'air_outlined', 'color': 0xFF0D9488},
    {'name': 'Cabin Filter Replacement', 'icon': 'filter_drama_outlined', 'color': 0xFF14B8A6},
    {'name': 'Brake Service', 'icon': 'album_outlined', 'color': 0xFFDC2626},
    {'name': 'Brake Pad Replacement', 'icon': 'layers_outlined', 'color': 0xFFEF4444},
    {'name': 'Brake Fluid Replacement', 'icon': 'water_drop_outlined', 'color': 0xFFF87171},
    {'name': 'Coolant Replacement', 'icon': 'severe_cold_outlined', 'color': 0xFF06B6D4},
    {'name': 'Transmission Fluid Service', 'icon': 'swap_horiz_outlined', 'color': 0xFF6366F1},
    {'name': 'Spark Plug Replacement', 'icon': 'bolt_outlined', 'color': 0xFFEAB308},
    {'name': 'Battery Service', 'icon': 'battery_charging_full_outlined', 'color': 0xFFF59E0B},
    {'name': 'Tire Rotation', 'icon': 'rotate_right_outlined', 'color': 0xFFEA580C},
    {'name': 'Wheel Alignment', 'icon': 'compass_calibration_outlined', 'color': 0xFFD97706},
    {'name': 'Suspension Service', 'icon': 'height_outlined', 'color': 0xFF7C3AED},
    {'name': 'AC Service', 'icon': 'ac_unit_outlined', 'color': 0xFF0284C7},
    {'name': 'Engine Service', 'icon': 'speed_outlined', 'color': 0xFF991B1B},
    {'name': 'General Inspection', 'icon': 'fact_check_outlined', 'color': 0xFF16A34A},
    {'name': 'Other', 'icon': 'more_horiz_outlined', 'color': 0xFF64748B},
  ];

  // Default Repair Categories (Module 8)
  static const List<Map<String, dynamic>> defaultRepairCategories = [
    {'name': 'Engine', 'icon': 'speed_outlined', 'color': 0xFFDC2626},
    {'name': 'Transmission', 'icon': 'swap_horiz_outlined', 'color': 0xFF9333EA},
    {'name': 'Brakes', 'icon': 'album_outlined', 'color': 0xFFB91C1C},
    {'name': 'Suspension', 'icon': 'height_outlined', 'color': 0xFF4F46E5},
    {'name': 'Electrical', 'icon': 'bolt_outlined', 'color': 0xFFEAB308},
    {'name': 'AC / HVAC', 'icon': 'ac_unit_outlined', 'color': 0xFF0284C7},
    {'name': 'Cooling System', 'icon': 'severe_cold_outlined', 'color': 0xFF06B6D4},
    {'name': 'Fuel System', 'icon': 'local_gas_station_outlined', 'color': 0xFFEA580C},
    {'name': 'Steering', 'icon': 'navigation_outlined', 'color': 0xFF2563EB},
    {'name': 'Tires', 'icon': 'tire_repair_outlined', 'color': 0xFF475569},
    {'name': 'Battery', 'icon': 'battery_alert_outlined', 'color': 0xFFD97706},
    {'name': 'Body Repair', 'icon': 'car_repair_outlined', 'color': 0xFF16A34A},
    {'name': 'Interior Repair', 'icon': 'airline_seat_recline_normal_outlined', 'color': 0xFF0D9488},
    {'name': 'Exhaust System', 'icon': 'air_outlined', 'color': 0xFF78716C},
    {'name': 'Other', 'icon': 'more_horiz_outlined', 'color': 0xFF64748B},
  ];

  // Reminder Priorities (Module 7)
  static const List<String> reminderPriorities = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  // Reminder Statuses (Module 7)
  static const List<String> reminderStatuses = [
    'Upcoming',
    'Due Soon',
    'Overdue',
    'Completed',
    'Snoozed',
    'Cancelled',
  ];

  // Reminder Types (Module 7)
  static const List<String> reminderTypes = [
    'Date-Based Reminder',
    'Mileage-Based Reminder',
    'Date and Mileage-Based Reminder',
  ];

  // Reminder Recurrence Units (Module 7)
  static const List<String> reminderRecurrenceUnits = [
    'None',
    'Days',
    'Weeks',
    'Months',
    'Years',
    'Miles',
    'Kilometers',
  ];

  // Service Statuses (Module 6)
  static const List<String> serviceStatuses = [
    'Scheduled',
    'In Progress',
    'Completed',
    'Cancelled',
  ];

  // Repair Statuses (Module 8)
  static const List<String> repairStatuses = [
    'Pending',
    'In Progress',
    'Completed',
    'Cancelled',
  ];

  // Tire Types (Module 9)
  static const List<String> tireTypes = [
    'All-Season',
    'Summer',
    'Winter',
    'All-Terrain',
    'Performance',
    'Touring',
    'Other',
  ];

  // Tire Statuses (Module 9)
  static const List<String> tireStatuses = [
    'Installed',
    'Stored',
    'Removed',
  ];

  // Tire Positions (Module 9)
  static const List<String> tirePositions = [
    'Front Left',
    'Front Right',
    'Rear Left',
    'Rear Right',
    'Spare',
  ];

  // Battery Types (Module 10)
  static const List<String> batteryTypes = [
    'Lead-Acid',
    'AGM',
    'EFB',
    'Lithium-Ion',
    'Other',
  ];

  // Battery Statuses (Module 10)
  static const List<String> batteryStatuses = [
    'Installed',
    'Stored',
    'Removed',
    'Replaced',
  ];

  // Checklist Inspection Types (Module 24)
  static const List<String> inspectionTypes = [
    'Daily Inspection',
    'Weekly Inspection',
    'Monthly Inspection',
    'Pre-Trip Inspection',
    'Post-Trip Inspection',
    'Seasonal Inspection',
    'Custom Inspection',
  ];

  // Checklist Item Statuses (Module 24)
  static const List<String> checklistItemStatuses = [
    'Good',
    'Needs Attention',
    'Critical',
    'Not Checked',
    'Not Applicable',
  ];

  // Overall Vehicle Condition (Module 24)
  static const List<String> overallVehicleConditions = [
    'Excellent',
    'Good',
    'Fair',
    'Needs Attention',
    'Critical',
  ];

  // Predefined Checklist Sections and Items (Module 24)
  static const Map<String, List<String>> predefinedChecklistSections = {
    'Exterior': [
      'Body Condition',
      'Paint Condition',
      'Windshield',
      'Windows',
      'Mirrors',
      'Headlights',
      'Taillights',
      'Turn Signals',
      'Exterior Lights',
      'Doors',
      'Locks',
    ],
    'Tires & Wheels': [
      'Front Left Tire',
      'Front Right Tire',
      'Rear Left Tire',
      'Rear Right Tire',
      'Spare Tire',
      'Tire Pressure',
      'Tire Condition',
      'Wheel Condition',
    ],
    'Engine & Fluids': [
      'Engine Oil',
      'Coolant',
      'Brake Fluid',
      'Transmission Fluid',
      'Washer Fluid',
      'Fluid Leaks',
      'Engine Condition',
    ],
    'Brakes & Suspension': [
      'Brake Condition',
      'Brake Noise',
      'Brake Pedal',
      'Suspension',
      'Steering',
    ],
    'Electrical & Battery': [
      'Battery Condition',
      'Battery Terminals',
      'Electrical Systems',
      'Dashboard Warning Lights',
    ],
    'Interior': [
      'Seats',
      'Seat Belts',
      'Dashboard',
      'Interior Lights',
      'Air Conditioning',
      'Heating System',
      'Wipers',
      'Horn',
    ],
  };

  // Note Categories (Module 26)
  static const List<String> defaultNoteCategories = [
    'General',
    'Maintenance',
    'Repair',
    'Fuel',
    'Tire',
    'Battery',
    'Inspection',
    'Insurance',
    'Registration',
    'Purchase',
    'Vehicle Condition',
    'Travel',
    'Other',
  ];

  // Alias for vehicleNoteCategories (used by NoteListView)
  static const List<String> vehicleNoteCategories = defaultNoteCategories;

  // Tire Rotation Patterns (Module 9)
  static const List<String> tireRotationPatterns = [
    'Forward Cross',
    'X-Pattern',
    'Rearward Cross',
    'Front-to-Back',
    'Side-to-Side',
    '5-Tire',
    'Custom',
  ];

  // Repair category name list (string-only alias for defaultRepairCategories)
  static List<String> get repairCategoryNames =>
      defaultRepairCategories.map((e) => e['name'] as String).toList();

  // ==================== PHASE 3 CONSTANTS ====================

  // Module 11: Insurance
  static const List<String> insuranceTypes = [
    'Liability Insurance',
    'Collision Insurance',
    'Comprehensive Insurance',
    'Personal Injury Protection',
    'Uninsured / Underinsured Motorist',
    'Full Coverage',
    'Other',
  ];

  static const List<String> paymentFrequencies = [
    'Monthly',
    'Quarterly',
    'Semi-Annually',
    'Annually',
    'One-Time',
    'Custom',
  ];

  static const List<String> insuranceStatuses = [
    'Active',
    'Upcoming',
    'Expired',
    'Cancelled',
    'Archived',
  ];

  // Module 12: Registration & Documents
  static const List<String> registrationTypes = [
    'Standard Registration',
    'Commercial Registration',
    'Temporary Registration',
    'Other',
  ];

  static const List<String> registrationStatuses = [
    'Active',
    'Upcoming',
    'Expired',
    'Renewed',
    'Cancelled',
  ];

  static const List<String> documentCategories = [
    'Vehicle Registration',
    'Vehicle Title',
    'Insurance',
    'Insurance Card',
    'Driving Permit',
    'Emission Certificate',
    'Inspection Certificate',
    'Tax Document',
    'Ownership Document',
    'Purchase Invoice',
    'Loan Document',
    'Lease Document',
    'Warranty Document',
    'Service Document',
    'Repair Invoice',
    'Other',
  ];

  static const List<String> documentStatuses = [
    'Active',
    'Upcoming Expiry',
    'Expired',
    'Archived',
  ];

  // Module 16: Loan & Lease
  static const List<String> loanTermUnits = ['Months', 'Years'];

  static const List<String> loanStatuses = [
    'Active',
    'Paid Off',
    'Overdue',
    'Cancelled',
    'Archived',
  ];

  static const List<String> leaseStatuses = [
    'Active',
    'Upcoming',
    'Expired',
    'Completed',
    'Cancelled',
    'Archived',
  ];

  // Module 18: Parts & Accessories
  static const List<String> partCategories = [
    'Engine Parts',
    'Electrical Parts',
    'Interior Accessories',
    'Exterior Accessories',
    'Safety Accessories',
    'Performance Accessories',
    'Audio & Electronics',
    'Lighting',
    'Tools',
    'Tires & Wheels',
    'Battery',
    'Other',
  ];

  static const List<String> partStatuses = [
    'Purchased',
    'Installed',
    'Stored',
    'Removed',
    'Replaced',
    'Returned',
  ];

  // Module 19: Warranties
  static const List<String> warrantyTypes = [
    'Manufacturer Warranty',
    'Bumper-to-Bumper Warranty',
    'Powertrain Warranty',
    'Federal Emissions Warranty',
    'CARB / EV Battery Warranty',
    'Certified Pre-Owned (CPO)',
    'Extended Warranty',
    'Parts Warranty',
    'Battery Warranty',
    'Tire Warranty',
    'Service Warranty',
    'Other',
  ];

  static const List<String> warrantyStatuses = [
    'Active',
    'Upcoming',
    'Expired',
    'Cancelled',
    'Archived',
  ];

  static const List<String> warrantyClaimStatuses = [
    'Submitted',
    'Under Review',
    'Approved',
    'Rejected',
    'Completed',
    'Cancelled',
  ];

  // Module 20: Vehicle Inspections (Official)
  static const List<String> officialInspectionTypes = [
    'State Safety & Emissions',
    'Smog Check',
    'OBD-II Emissions Test',
    'Safety Inspection',
    'Emissions Inspection',
    'State Inspection',
    'Annual Inspection',
    'VIN Verification',
    'Commercial Vehicle Inspection',
    'Pre-Purchase Inspection',
    'Government Inspection',
    'Other',
  ];

  static const List<String> inspectionResults = [
    'Passed',
    'Failed',
    'Conditional Pass',
    'Pending',
    'Not Completed',
  ];

  static const List<String> officialInspectionStatuses = [
    'Upcoming',
    'Completed',
    'Failed',
    'Overdue',
    'Cancelled',
  ];

  // Module 25: Emergency & Roadside Assistance
  static const List<String> emergencyContactTypes = [
    'Emergency Contact',
    'Mechanic',
    'Towing Service',
    'Roadside Assistance',
    'Insurance Agent',
    'Insurance Provider',
    'Service Center',
    'Dealer',
    'Other',
  ];

  static const List<String> assistanceTypes = [
    'Towing',
    'Flat Tire Assistance',
    'Battery Jump Start',
    'Battery Replacement',
    'Fuel Delivery',
    'Lockout Assistance',
    'Mechanical Assistance',
    'Accident Assistance',
    'Other',
  ];

  static const List<String> planStatuses = [
    'Active',
    'Upcoming',
    'Expired',
    'Cancelled',
    'Archived',
  ];

  static const List<String> accidentTypes = [
    'Collision',
    'Rear-End',
    'Side-Impact',
    'Fender Bender',
    'Hit and Run',
    'Single Vehicle',
    'Weather / Natural',
    'Vandalism',
    'Other',
  ];

  static const List<String> accidentStatuses = [
    'Recorded',
    'Insurance Claim Pending',
    'Under Review',
    'Repair Pending',
    'Repaired',
    'Closed',
  ];

  // ==================== PHASE 4 CONSTANTS ====================

  // Module 21: Trips (Includes IRS tax-deductible categories)
  static const List<String> tripTypes = [
    'Personal',
    'Business',
    'Daily Commute',
    'Medical',
    'Charity',
    'Family Trip',
    'Vacation',
    'Road Trip',
    'Other',
  ];

  // Default IRS Standard Mileage Rates ($/mile)
  static const double irsDefaultBusinessRate = 0.70;
  static const double irsDefaultMedicalRate = 0.21;
  static const double irsDefaultCharityRate = 0.14;

  // Valuation Sources
  static const List<String> usValuationSources = [
    'Market Guide Value',
    'Dealer Appraisal',
    'Online Marketplace',
    'Private Party',
    'Trade-In',
    'Auction Estimate',
    'Manual Estimate',
  ];

  // Generic Roadside Assistance Providers
  static const List<String> usRoadsideProviders = [
    'Auto Club Roadside',
    'Insurance Roadside',
    'Manufacturer Roadside',
    'Credit Card Roadside',
    'Independent Towing',
    'Membership Motor Club',
  ];

  static const List<String> tripExpenseCategories = [
    'Fuel',
    'Toll',
    'Parking',
    'Food',
    'Accommodation',
    'Maintenance',
    'Other',
  ];

  // Module 26: Parking
  static const List<String> parkingTypes = [
    'Street Parking',
    'Garage Parking',
    'Private Parking',
    'Public Parking',
    'Airport Parking',
    'Shopping Center Parking',
    'Residential Parking',
    'Other',
  ];

  // Module 27: Resale & Valuation
  static const List<String> resaleStatuses = [
    'Not For Sale',
    'Preparing For Sale',
    'Listed For Sale',
    'Negotiation',
    'Sold',
    'Cancelled',
  ];

  // Module 24 Extension: Checklist Priorities
  static const List<String> checklistPriorities = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  // ==================== PHASE 5 CONSTANTS ====================

  // Module 28: Budgets
  static const List<String> budgetTypes = [
    'Monthly',
    'Quarterly',
    'Yearly',
    'Custom',
  ];

  static const List<String> budgetCategories = [
    'All Categories',
    'Fuel',
    'Maintenance',
    'Repairs',
    'Insurance',
    'Registration',
    'Loan Payments',
    'Lease Payments',
    'Parking',
    'Tolls',
    'Parts & Accessories',
    'Inspections',
    'Cleaning & Detailing',
    'Emergency',
    'Other',
  ];

  // Module 30: Forecasting
  static const List<String> forecastMethods = [
    'Historical Average',
    'User-Defined Estimate',
    'Fixed Monthly Amount',
    'Fixed Yearly Amount',
  ];

  // Module 33: Preferences
  static const List<String> supportedCurrencies = [
    '\$ (USD)',
    '€ (EUR)',
    '£ (GBP)',
    '₹ (INR)',
    'C\$ (CAD)',
    'A\$ (AUD)',
  ];

  static const List<String> dateFormats = [
    'MM/dd/yyyy',
    'MMM dd, yyyy',
    'yyyy-MM-dd',
    'dd/MM/yyyy',
  ];

  static const List<String> themeModes = [
    'System',
    'Light',
    'Dark',
  ];
}
