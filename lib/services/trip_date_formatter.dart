import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Utility class for timezone-aware, US-standard formatting for trip dates, times, currencies, and distances.
class TripDateFormatter {
  static final DateFormat _usDateTimeFormat = DateFormat('MMM d, y · h:mm a');
  static final DateFormat _usDateFormat = DateFormat('MMM d, y');
  static final DateFormat _usTimeFormat = DateFormat('h:mm a');
  static final DateFormat _monthYearFormat = DateFormat('MMM y');
  static final DateFormat _monthShortFormat = DateFormat('MMM');
  static final NumberFormat _currencyFormat = NumberFormat.simpleCurrency(decimalDigits: 2, locale: 'en_US');
  static final NumberFormat _compactCurrencyFormat = NumberFormat.compactSimpleCurrency(locale: 'en_US');
  static final NumberFormat _distanceFormat = NumberFormat('#,##0.0', 'en_US');
  static final NumberFormat _wholeDistanceFormat = NumberFormat('#,##0', 'en_US');

  /// Formats in US format: "Oct 21, 2026 · 12:45 PM"
  static String formatTripDateTime(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return _usDateTimeFormat.format(converted);
  }

  /// Formats date only: "Oct 21, 2026"
  static String formatTripDate(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return _usDateFormat.format(converted);
  }

  /// Formats time only: "12:45 PM"
  static String formatTripTime(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return _usTimeFormat.format(converted);
  }

  /// Formats month and year: "Oct 2026"
  static String formatMonthYear(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return _monthYearFormat.format(converted);
  }

  /// Formats short month: "Oct"
  static String formatMonthShort(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return _monthShortFormat.format(converted);
  }

  /// Formats currency with two decimals: "$1,250.50"
  static String formatCurrency(double amount) {
    if (amount.isNaN || amount.isInfinite) return '\$0.00';
    return _currencyFormat.format(amount);
  }

  /// Formats currency compactly for charts/badges: "$1.2K" or "$250"
  static String formatCompactCurrency(double amount) {
    if (amount.isNaN || amount.isInfinite) return '\$0';
    if (amount < 1000) return formatCurrency(amount);
    return _compactCurrencyFormat.format(amount);
  }

  /// Formats distance with unit: "1,250.5 mi" or "1,250 mi"
  static String formatDistance(double miles, {bool includeDecimals = true}) {
    if (miles.isNaN || miles.isInfinite || miles < 0) return '0 mi';
    if (!includeDecimals || miles >= 100) {
      return '${_wholeDistanceFormat.format(miles.round())} mi';
    }
    return '${_distanceFormat.format(miles)} mi';
  }

  /// Converts a [DateTime] into the target IANA timezone location if valid, or device local time.
  static DateTime convertToTimezone(DateTime dateTime, String? timeZoneName) {
    if (timeZoneName != null && timeZoneName.isNotEmpty) {
      try {
        final location = tz.getLocation(timeZoneName);
        return tz.TZDateTime.from(dateTime, location);
      } catch (_) {
        // Fallback to local
      }
    }
    return dateTime.toLocal();
  }

  /// Computes start of day (00:00:00.000) in target timezone
  static DateTime startOfDay(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return DateTime(converted.year, converted.month, converted.day, 0, 0, 0, 0);
  }

  /// Computes end of day (23:59:59.999) in target timezone
  static DateTime endOfDay(DateTime dateTime, {String? timeZoneName}) {
    final converted = convertToTimezone(dateTime, timeZoneName);
    return DateTime(converted.year, converted.month, converted.day, 23, 59, 59, 999);
  }
}
