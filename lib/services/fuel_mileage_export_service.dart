import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:usa_gas_price/model/garage_models.dart';
import 'package:usa_gas_price/services/fuel_and_mileage_calculator_service.dart';

/// Local CSV and PDF generation service for Fuel Economy and Business Mileage reports.
/// 100% offline, deterministic, zero external network calls.
class FuelMileageExportService {
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _shortDateFormat = DateFormat('yyyy-MM-dd');
  static final NumberFormat _currencyFormat =
      NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  static final NumberFormat _numFormat = NumberFormat('#,##0.0', 'en_US');

  // ==========================================
  // PURE DART RFC-4180 CSV ENCODER
  // ==========================================
  static String _convertToCsv(List<List<dynamic>> rows) {
    return rows.map((row) {
      return row.map((item) {
        final val = item?.toString() ?? '';
        if (val.contains(',') ||
            val.contains('"') ||
            val.contains('\n') ||
            val.contains('\r')) {
          return '"${val.replaceAll('"', '""')}"';
        }
        return val;
      }).join(',');
    }).join('\r\n');
  }

  // ==========================================
  // CSV GENERATION
  // ==========================================

  /// Generates a CSV string of Business Mileage logs for a tax year
  static String generateBusinessMileageCsv({
    required List<BusinessTripModel> trips,
    required Map<String, VehicleProfile> vehicleMap,
    required int taxYear,
    TaxYearRateConfig? rateConfig,
  }) {
    final List<List<dynamic>> rows = [
      [
        'Trip ID',
        'Date & Time',
        'Tax Year',
        'Vehicle Nickname',
        'Category',
        'Trip Purpose',
        'Client / Business',
        'Start Location',
        'Destination',
        'Start Odometer (mi)',
        'End Odometer (mi)',
        'Business Miles',
        'Business Use %',
        'Rate per Mile (\$/mi)',
        'Estimated Deduction (\$)',
        'Notes',
      ]
    ];

    for (final trip in trips) {
      final vehicle = vehicleMap[trip.vehicleId];
      final vehicleName = vehicle?.nickname ?? 'Unknown Vehicle';
      final deduction = trip.estimatedDeduction ??
          (rateConfig != null && trip.isDeductible
              ? trip.businessMiles *
                  (trip.businessUsePercentage / 100.0) *
                  rateConfig.ratePerMile
              : 0.0);

      rows.add([
        trip.id,
        _dateFormat.format(trip.dateTime),
        taxYear,
        vehicleName,
        trip.category.displayName,
        trip.purpose.displayName,
        trip.clientOrBusinessName ?? '',
        trip.startLocation ?? '',
        trip.destination ?? '',
        trip.startOdometer.toStringAsFixed(1),
        trip.endOdometer.toStringAsFixed(1),
        trip.businessMiles.toStringAsFixed(1),
        '${trip.businessUsePercentage.toStringAsFixed(0)}%',
        trip.userRatePerMile != null
            ? trip.userRatePerMile!.toStringAsFixed(3)
            : (rateConfig?.ratePerMile.toStringAsFixed(3) ?? 'N/A'),
        deduction > 0 ? deduction.toStringAsFixed(2) : '0.00',
        trip.notes ?? '',
      ]);
    }

    return _convertToCsv(rows);
  }

  /// Generates a CSV string of Fuel Fill-Up history
  static String generateFuelFillUpCsv({
    required List<FuelFillUpModel> fillUps,
    required Map<String, VehicleProfile> vehicleMap,
  }) {
    final List<List<dynamic>> rows = [
      [
        'Fill-Up ID',
        'Date & Time',
        'Vehicle Nickname',
        'Odometer (mi)',
        'Distance Driven (mi)',
        'Gallons (gal)',
        'Total Paid (\$)',
        'Price per Gallon (\$/gal)',
        'Full Tank?',
        'Calculated MPG',
        'Cost per Mile (\$/mi)',
        'Fuel Station',
        'Notes',
      ]
    ];

    for (final fill in fillUps) {
      final vehicle = vehicleMap[fill.vehicleId];
      final vehicleName = vehicle?.nickname ?? 'Unknown Vehicle';

      rows.add([
        fill.id,
        _dateFormat.format(fill.dateTime),
        vehicleName,
        fill.odometer.toStringAsFixed(1),
        fill.distanceSincePrevious?.toStringAsFixed(1) ?? 'N/A',
        fill.gallons.toStringAsFixed(3),
        fill.totalCost.toStringAsFixed(2),
        fill.pricePerGallon.toStringAsFixed(3),
        fill.isFullTank ? 'Yes (Full Tank)' : 'No (Partial)',
        fill.calculatedMpg?.toStringAsFixed(1) ?? 'N/A',
        fill.costPerMile != null ? fill.costPerMile!.toStringAsFixed(3) : 'N/A',
        fill.stationName ?? '',
        fill.notes ?? '',
      ]);
    }

    return _convertToCsv(rows);
  }

  /// Generates a CSV string of EV Charging sessions
  static String generateEvChargingCsv({
    required List<EvChargingLogModel> logs,
    required Map<String, VehicleProfile> vehicleMap,
  }) {
    final List<List<dynamic>> rows = [
      [
        'Session ID',
        'Date & Time',
        'Vehicle Nickname',
        'Odometer (mi)',
        'Distance (mi)',
        'Energy Added (kWh)',
        'Total Cost (\$)',
        'Price per kWh (\$/kWh)',
        'Charging Type',
        'Efficiency (kWh/100mi)',
        'Cost per Mile (\$/mi)',
        'Session Fee (\$)',
        'Notes',
      ]
    ];

    for (final log in logs) {
      final vehicle = vehicleMap[log.vehicleId];
      final vehicleName = vehicle?.nickname ?? 'Unknown Vehicle';

      rows.add([
        log.id,
        _dateFormat.format(log.dateTime),
        vehicleName,
        log.odometer.toStringAsFixed(1),
        log.distanceSincePrevious?.toStringAsFixed(1) ?? 'N/A',
        log.kwhAdded.toStringAsFixed(2),
        log.totalCost.toStringAsFixed(2),
        log.pricePerKwh.toStringAsFixed(3),
        log.chargingType.displayName,
        log.kwhPer100Miles?.toStringAsFixed(1) ?? 'N/A',
        log.costPerMile != null ? log.costPerMile!.toStringAsFixed(3) : 'N/A',
        log.chargingFee?.toStringAsFixed(2) ?? '0.00',
        log.notes ?? '',
      ]);
    }

    return _convertToCsv(rows);
  }

  // ==========================================
  // PDF GENERATION
  // ==========================================

  /// Generates a formatted PDF Document for IRS Business Mileage Tax Report
  static Future<pw.Document> generateBusinessMileagePdf({
    required List<BusinessTripModel> trips,
    required Map<String, VehicleProfile> vehicleMap,
    required int taxYear,
    TaxYearRateConfig? rateConfig,
    String? vehicleId,
  }) async {
    final pdf = pw.Document();
    final summary = FuelAndMileageCalculatorService.calculateTaxYearSummary(
      taxYear: taxYear,
      trips: trips,
      rateConfig: rateConfig,
      vehicleId: vehicleId,
    );

    final selectedVehicle = vehicleId != null ? vehicleMap[vehicleId] : null;
    final vehicleTitle = selectedVehicle?.nickname ?? 'All Garage Vehicles';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'US Business Mileage Tax Report',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Tax Year $taxYear - $vehicleTitle',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Generated: ${_shortDateFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                    ),
                    pw.Text(
                      'User-Verified Records',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                    ),
                  ],
                ),
              ],
            ),
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 8),

            // Mandatory Tax Disclaimer
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(4),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Text(
                'IMPORTANT TAX NOTICE: This report contains user-entered mileage logs and mathematical deductions based on user-configured mileage rates. It does not constitute formal tax advice or guarantee IRS deductibility. Confirm eligibility with a certified tax professional under applicable IRS regulations.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
              ),
            ),
            pw.SizedBox(height: 12),

            // Summary Metrics Table
            pw.Text(
              'Tax Year Summary ($taxYear)',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Metric', isHeader: true),
                    _buildTableCell('Recorded Value', isHeader: true),
                  ],
                ),
                pw.TableRow(children: [
                  _buildTableCell('Total Business Miles'),
                  _buildTableCell('${_numFormat.format(summary.totalBusinessMiles)} mi'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('User-Configured Mileage Rate'),
                  _buildTableCell(summary.ratePerMile != null
                      ? '${_currencyFormat.format(summary.ratePerMile)} / mile'
                      : 'Not configured'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Estimated Mileage Deduction'),
                  _buildTableCell(
                    summary.totalEstimatedDeduction != null
                        ? _currencyFormat.format(summary.totalEstimatedDeduction)
                        : 'Rate needed for deduction',
                    isBold: true,
                  ),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Total Qualifying Business Trips'),
                  _buildTableCell('${summary.businessTripCount} trips'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Average Miles per Trip'),
                  _buildTableCell('${_numFormat.format(summary.averageMilesPerBusinessTrip)} mi'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Total Personal Miles Recorded'),
                  _buildTableCell('${_numFormat.format(summary.totalPersonalMiles)} mi'),
                ]),
              ],
            ),
            pw.SizedBox(height: 14),

            // Monthly Breakdown Table
            pw.Text(
              'Monthly Business Mileage Breakdown',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Month', isHeader: true),
                    _buildTableCell('Business Miles', isHeader: true),
                    _buildTableCell('Est. Deduction', isHeader: true),
                  ],
                ),
                ...List.generate(12, (index) {
                  final m = index + 1;
                  final monthName = DateFormat('MMMM').format(DateTime(taxYear, m, 1));
                  final miles = summary.businessMilesByMonth[m] ?? 0.0;
                  final ded = summary.ratePerMile != null
                      ? miles * summary.ratePerMile!
                      : 0.0;

                  return pw.TableRow(children: [
                    _buildTableCell(monthName),
                    _buildTableCell('${_numFormat.format(miles)} mi'),
                    _buildTableCell(summary.ratePerMile != null
                        ? _currencyFormat.format(ded)
                        : 'N/A'),
                  ]);
                }),
              ],
            ),
            pw.SizedBox(height: 14),

            // Detailed Trips Log Table
            pw.Text(
              'Detailed Trip Log (${trips.length} entries)',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Date', isHeader: true),
                    _buildTableCell('Vehicle', isHeader: true),
                    _buildTableCell('Purpose', isHeader: true),
                    _buildTableCell('Client / Notes', isHeader: true),
                    _buildTableCell('Odo Start - End', isHeader: true),
                    _buildTableCell('Miles', isHeader: true),
                    _buildTableCell('Deduction', isHeader: true),
                  ],
                ),
                ...trips.map((t) {
                  final vName = vehicleMap[t.vehicleId]?.nickname ?? 'Vehicle';
                  final ded = t.estimatedDeduction ??
                      (summary.ratePerMile != null && t.isDeductible
                          ? t.businessMiles *
                              (t.businessUsePercentage / 100.0) *
                              summary.ratePerMile!
                          : 0.0);

                  return pw.TableRow(children: [
                    _buildTableCell(_shortDateFormat.format(t.dateTime)),
                    _buildTableCell(vName),
                    _buildTableCell(t.purpose.displayName),
                    _buildTableCell(t.clientOrBusinessName ?? t.notes ?? '-'),
                    _buildTableCell(
                        '${t.startOdometer.toStringAsFixed(0)} - ${t.endOdometer.toStringAsFixed(0)}'),
                    _buildTableCell('${t.businessMiles.toStringAsFixed(1)} mi'),
                    _buildTableCell(t.isDeductible && summary.ratePerMile != null
                        ? _currencyFormat.format(ded)
                        : '-'),
                  ]);
                }),
              ],
            ),
          ];
        },
      ),
    );

    return pdf;
  }

  /// Generates a formatted PDF Document for Fuel Fill-Up & Vehicle Economy Report
  static Future<pw.Document> generateFuelFillUpPdf({
    required List<FuelFillUpModel> fillUps,
    required Map<String, VehicleProfile> vehicleMap,
    String? vehicleId,
  }) async {
    final pdf = pw.Document();
    final stats = FuelAndMileageCalculatorService.calculateFuelStats(fillUps);
    final selectedVehicle = vehicleId != null ? vehicleMap[vehicleId] : null;
    final vehicleTitle = selectedVehicle?.nickname ?? 'All Fleet Vehicles';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Vehicle Fuel Economy & Fill-Up History',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      vehicleTitle,
                      style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.Text(
                  'Generated: ${_shortDateFormat.format(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ],
            ),
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 10),

            // Summary Cards Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Metric', isHeader: true),
                    _buildTableCell('Value', isHeader: true),
                  ],
                ),
                pw.TableRow(children: [
                  _buildTableCell('Total Fill-Ups Recorded'),
                  _buildTableCell('${stats.totalFillUps}'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Total Fuel Purchased'),
                  _buildTableCell('${_numFormat.format(stats.totalGallons)} gallons'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Total Fuel Expenditure'),
                  _buildTableCell(_currencyFormat.format(stats.totalFuelCost), isBold: true),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Latest Valid MPG'),
                  _buildTableCell(stats.latestMpg != null
                      ? '${stats.latestMpg!.toStringAsFixed(1)} MPG'
                      : 'Incomplete full-tank sequence'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Average Full-Tank MPG'),
                  _buildTableCell(stats.averageMpg != null
                      ? '${stats.averageMpg!.toStringAsFixed(1)} MPG'
                      : 'N/A'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Average Cost per Mile'),
                  _buildTableCell(stats.averageCostPerMile != null
                      ? '${_currencyFormat.format(stats.averageCostPerMile)} / mi'
                      : 'N/A'),
                ]),
                pw.TableRow(children: [
                  _buildTableCell('Average Pump Price'),
                  _buildTableCell(stats.averagePricePerGallon != null
                      ? '${_currencyFormat.format(stats.averagePricePerGallon)} / gal'
                      : 'N/A'),
                ]),
              ],
            ),
            pw.SizedBox(height: 16),

            // Detailed Fill-Up Table
            pw.Text(
              'Fill-Up History Records',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Date', isHeader: true),
                    _buildTableCell('Vehicle', isHeader: true),
                    _buildTableCell('Odo (mi)', isHeader: true),
                    _buildTableCell('Gallons', isHeader: true),
                    _buildTableCell('Paid', isHeader: true),
                    _buildTableCell('\$/gal', isHeader: true),
                    _buildTableCell('Type', isHeader: true),
                    _buildTableCell('MPG', isHeader: true),
                  ],
                ),
                ...fillUps.map((f) {
                  final vName = vehicleMap[f.vehicleId]?.nickname ?? 'Vehicle';
                  return pw.TableRow(children: [
                    _buildTableCell(_shortDateFormat.format(f.dateTime)),
                    _buildTableCell(vName),
                    _buildTableCell(f.odometer.toStringAsFixed(0)),
                    _buildTableCell(f.gallons.toStringAsFixed(2)),
                    _buildTableCell(_currencyFormat.format(f.totalCost)),
                    _buildTableCell(_currencyFormat.format(f.pricePerGallon)),
                    _buildTableCell(f.isFullTank ? 'Full' : 'Part'),
                    _buildTableCell(f.calculatedMpg != null
                        ? f.calculatedMpg!.toStringAsFixed(1)
                        : '-'),
                  ]);
                }),
              ],
            ),
          ];
        },
      ),
    );

    return pdf;
  }

  // --- Helper Table Cell Builder ---
  static pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    bool isBold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 8 : 7.5,
          fontWeight: (isHeader || isBold) ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  // ==========================================
  // LOCAL FILE SHARING & WRITING
  // ==========================================

  /// Saves a CSV string to temporary file and triggers local share sheet
  static Future<void> shareCsvFile({
    required String csvContent,
    required String filename,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename');
    await file.writeAsString(csvContent);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        text: 'Exported report: $filename',
      ),
    );
  }

  /// Saves a PDF Document to temporary file and triggers local share sheet
  static Future<void> sharePdfDocument({
    required pw.Document pdf,
    required String filename,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename');
    final bytes = await pdf.save();
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text: 'Exported report: $filename',
      ),
    );
  }
}
