import 'package:intl/intl.dart';
import '../../data/models/app_settings_model.dart';

class AppFormatters {
  AppFormatters._();

  static String _currencySymbol = '\$';
  static String _datePattern = 'MM/dd/yyyy';
  static String _timeFormat = '12h';
  static String _distanceUnit = 'mi';
  static String _fuelUnit = 'US Gallons';
  static String _fuelEconomyUnit = 'MPG';
  static double _irsBusinessRate = 0.70;

  static String get currencySymbol => _currencySymbol;
  static String get datePattern => _datePattern;
  static String get timeFormat => _timeFormat;
  static String get distanceUnit => _distanceUnit;
  static String get fuelUnit => _fuelUnit;
  static String get fuelEconomyUnit => _fuelEconomyUnit;
  static double get irsBusinessRate => _irsBusinessRate;

  static final NumberFormat _numberFormat = NumberFormat('#,##0.##');
  static final NumberFormat _integerFormat = NumberFormat('#,##0');
  static final DateFormat _monthYearFormat = DateFormat('MMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('yyyy-MM-dd');

  static void configure({
    String? currencySymbol,
    String? dateFormat,
    String? timeFormat,
    String? distanceUnit,
    String? fuelUnit,
    String? fuelEconomyUnit,
    double? irsBusinessRate,
  }) {
    if (currencySymbol != null && currencySymbol.isNotEmpty) {
      _currencySymbol = currencySymbol;
    }
    if (dateFormat != null && dateFormat.isNotEmpty) {
      _datePattern = dateFormat;
    }
    if (timeFormat != null && timeFormat.isNotEmpty) {
      _timeFormat = timeFormat;
    }
    if (distanceUnit != null && distanceUnit.isNotEmpty) {
      _distanceUnit = distanceUnit;
    }
    if (fuelUnit != null && fuelUnit.isNotEmpty) {
      _fuelUnit = fuelUnit;
    }
    if (fuelEconomyUnit != null && fuelEconomyUnit.isNotEmpty) {
      _fuelEconomyUnit = fuelEconomyUnit;
    }
    if (irsBusinessRate != null && irsBusinessRate > 0) {
      _irsBusinessRate = irsBusinessRate;
    }
  }

  static void applySettings(ApplicationSettingsModel settings) {
    configure(
      currencySymbol: settings.currencySymbol,
      dateFormat: settings.dateFormat,
      timeFormat: settings.timeFormat,
      distanceUnit: settings.distanceUnit,
      fuelUnit: settings.fuelUnit,
      fuelEconomyUnit: settings.fuelEconomyUnit,
      irsBusinessRate: settings.irsBusinessRate,
    );
  }

  static void resetDefaults() {
    _currencySymbol = '\$';
    _datePattern = 'MM/dd/yyyy';
    _timeFormat = '12h';
    _distanceUnit = 'mi';
    _fuelUnit = 'US Gallons';
    _fuelEconomyUnit = 'MPG';
    _irsBusinessRate = 0.70;
  }

  static String currency(num? amount, {String? symbol}) {
    final sym = symbol ?? _currencySymbol;
    if (amount == null) return '${sym}0.00';
    final formatter = NumberFormat.currency(symbol: sym, decimalDigits: 2);
    return formatter.format(amount);
  }

  static String compactCurrency(num? amount, {String? symbol}) {
    final sym = symbol ?? _currencySymbol;
    if (amount == null) return '${sym}0';
    final v = amount.toDouble();
    if (v.abs() >= 1000) {
      return '$sym${(v / 1000).toStringAsFixed(1)}k';
    }
    return '$sym${v.toInt()}';
  }

  static String number(num? value) {
    if (value == null) return '0';
    return _numberFormat.format(value);
  }

  static String integer(num? value) {
    if (value == null) return '0';
    return _integerFormat.format(value.round());
  }

  static String distance(num? odometer, {String? unit}) {
    final u = unit ?? _distanceUnit;
    if (odometer == null) return '0 $u';
    return '${_integerFormat.format(odometer.round())} $u';
  }

  static String shortFuelUnit([String? unit]) {
    final u = unit ?? _fuelUnit;
    switch (u) {
      case 'US Gallons':
        return 'gal';
      case 'Imperial Gallons':
        return 'imp gal';
      case 'Liters':
        return 'L';
      case 'kWh':
        return 'kWh';
      default:
        return u;
    }
  }

  /// Formats a `HH:mm` string into 12-hour (`h:mm AM/PM`) or 24-hour based on user preference.
  static String formatTime(String? hhMm) {
    if (hhMm == null || hhMm.trim().isEmpty) return '';
    final parts = hhMm.trim().split(':');
    if (parts.length < 2) return hhMm;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return hhMm;
    if (_timeFormat == '24h') {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }

  /// Calculates estimated IRS standard mileage deduction in USD for a trip distance and type.
  static double estimateIrsDeduction({
    required double distance,
    required String distanceUnit,
    required String tripType,
  }) {
    if (distance <= 0) return 0.0;
    final miles = distanceUnit.toLowerCase().startsWith('km') ? distance / 1.609344 : distance;
    switch (tripType) {
      case 'Business':
        return miles * _irsBusinessRate;
      case 'Medical':
        return miles * 0.21;
      case 'Charity':
        return miles * 0.14;
      default:
        return 0.0;
    }
  }

  static String fuelQuantity(num? quantity, {String? unit}) {
    final u = unit ?? shortFuelUnit(_fuelUnit);
    if (quantity == null) return '0.00 $u';
    return '${quantity.toStringAsFixed(2)} $u';
  }

  /// Formats a raw `distance / fuelQuantity` economy value into the user's
  /// preferred fuel economy unit (`MPG`, `KM/L`, `L/100KM`, or `mi/kWh`).
  static String formatFuelEconomy(double? rawDistancePerUnit, {String? recordFuelUnit}) {
    if (rawDistancePerUnit == null || rawDistancePerUnit <= 0) return '--';

    final effectiveFuelUnit = recordFuelUnit ?? _fuelUnit;
    if (effectiveFuelUnit == 'kWh') {
      final miPerKwh = _distanceUnit == 'km' ? (rawDistancePerUnit / 1.609344) : rawDistancePerUnit;
      if (_fuelEconomyUnit == 'KM/L' || _fuelEconomyUnit == 'L/100KM') {
        final kmPerKwh = _distanceUnit == 'km' ? rawDistancePerUnit : (rawDistancePerUnit * 1.609344);
        return '${kmPerKwh.toStringAsFixed(2)} km/kWh';
      }
      return '${miPerKwh.toStringAsFixed(2)} mi/kWh';
    }

    // Convert raw distance-per-fuel-unit into km/L first as canonical intermediate
    final distToKm = _distanceUnit == 'km' ? 1.0 : 1.609344;
    final fuelToLiters = switch (effectiveFuelUnit) {
      'US Gallons' => 3.785411784,
      'Imperial Gallons' => 4.54609,
      _ => 1.0,
    };
    final kmPerLiter = rawDistancePerUnit * (distToKm / fuelToLiters);

    switch (_fuelEconomyUnit) {
      case 'KM/L':
        return '${kmPerLiter.toStringAsFixed(1)} km/L';
      case 'L/100KM':
        final lPer100 = kmPerLiter > 0 ? 100.0 / kmPerLiter : 0.0;
        return '${lPer100.toStringAsFixed(1)} L/100km';
      case 'mi/kWh':
        final mpg = kmPerLiter * (3.785411784 / 1.609344);
        return '${mpg.toStringAsFixed(1)} mpg';
      case 'MPG':
      default:
        // US MPG
        final mpg = kmPerLiter * (3.785411784 / 1.609344);
        return '${mpg.toStringAsFixed(1)} mpg';
    }
  }

  static String date(DateTime? date) {
    if (date == null) return '';
    try {
      return DateFormat(_datePattern).format(date);
    } catch (_) {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  static String dateFromString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final parsed = DateTime.parse(dateStr);
      return date(parsed);
    } catch (_) {
      return dateStr;
    }
  }

  static String monthYear(DateTime? date) {
    if (date == null) return '';
    return _monthYearFormat.format(date);
  }

  static String dateToIso(DateTime date) {
    return _shortDateFormat.format(date);
  }

  static String dateString(String? dateStr) => dateFromString(dateStr);
}

typedef Formatters = AppFormatters;
