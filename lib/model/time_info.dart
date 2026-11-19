import 'dart:async';
import 'dart:convert';

List<Timeinfo> timeinfoFromJson(String str) =>
    List<Timeinfo>.from(json.decode(str).map((x) => Timeinfo.fromJson(x)));

String timeinfoToJson(List<Timeinfo> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Timeinfo {
  String city;
  String time;
  String country;
  DateTime? dateTime;
  DateTime? timerCurrentTime;
  Timer? timer;
  bool isFavourit;
  String? timezoneId;
  String? flag;
  String? state;
  String? region;
  String? utcOffset;
  String? timeDiff;

  Timeinfo({
    this.city = "",
    this.time = "",
    this.country = "",
    this.timerCurrentTime,
    this.dateTime,
    this.timer,
    this.isFavourit = false,
    this.timezoneId,
    this.flag,
    this.state,
    this.region,
    this.utcOffset,
    this.timeDiff,
  });

  bool get isDayTime {
    if (timerCurrentTime != null) {
      final hour = timerCurrentTime!.hour;
      return hour >= 6 && hour < 18;
    }
    // Fallback: parse hour from time string if available
    final trimmed = time.trim().toUpperCase();
    if (trimmed.isNotEmpty) {
      if (trimmed.endsWith('AM')) {
        final match = RegExp(r'^(\d{1,2})').firstMatch(trimmed);
        if (match != null) {
          final h = int.tryParse(match.group(1)!) ?? 12;
          return h >= 6 && h < 12; // 6 AM - 11:59 AM is day; 12 AM, 1..5 AM is night
        }
      } else if (trimmed.endsWith('PM')) {
        final match = RegExp(r'^(\d{1,2})').firstMatch(trimmed);
        if (match != null) {
          final h = int.tryParse(match.group(1)!) ?? 12;
          return h == 12 || (h >= 1 && h < 6); // 12 PM - 5:59 PM is day; 6 PM - 11 PM is night
        }
      } else if (trimmed.contains(':')) {
        final parts = trimmed.split(':');
        final h = int.tryParse(parts[0]) ?? 12;
        return h >= 6 && h < 18;
      }
    }
    return true;
  }

  /// Relative day string: "Today", "Tomorrow", "Yesterday"
  String get relativeDay {
    if (timerCurrentTime == null) return "Today";
    final now = DateTime.now();
    final localDate = DateTime.utc(now.year, now.month, now.day);
    final targetDate = DateTime.utc(
      timerCurrentTime!.year,
      timerCurrentTime!.month,
      timerCurrentTime!.day,
    );
    final diffDays = targetDate.difference(localDate).inDays;
    if (diffDays == 0) return "Today";
    if (diffDays > 0) return "Tomorrow";
    return "Yesterday";
  }

  factory Timeinfo.fromJson(Map<String, dynamic> json) {
    DateTime? parsedTime;
    if (json["currentTime"] != null) {
      try {
        parsedTime = DateTime.parse(json["currentTime"]);
      } catch (_) {}
    }
    return Timeinfo(
      city: json["city"] ?? "",
      time: json["time"] ?? "",
      country: json["country"] ?? "",
      timezoneId: json["timezoneId"],
      flag: json["flag"],
      state: json["state"],
      region: json["region"],
      utcOffset: json["utcOffset"],
      timeDiff: json["timeDiff"],
      isFavourit: json["isFavourit"] ?? true,
      timerCurrentTime: parsedTime,
    );
  }

  Map<String, dynamic> toJson() => {
        "city": city,
        "time": time,
        "country": country,
        "timezoneId": timezoneId,
        "flag": flag,
        "state": state,
        "region": region,
        "utcOffset": utcOffset,
        "timeDiff": timeDiff,
        "isFavourit": isFavourit,
        "currentTime": timerCurrentTime?.toIso8601String(),
      };
}
