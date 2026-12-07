import 'package:intl/intl.dart';

//this basically is to convert date/day/time from calendar to string
class DateConverted {
  // API contract: ISO date, e.g. 2026-12-03.
  static String getDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String getDay(int day) {
    switch (day) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Sunday';
    }
  }

  // API contract: 24h time, e.g. 09:00.
  static String getTime(int time) {
    final hour = time + 9;
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  // Display label for a slot, e.g. 9:00 AM / 1:00 PM.
  static String getTimeLabel(int time) {
    final hour = time + 9;
    final label = hour > 12 ? '${hour - 12}:00 PM' : '$hour:00 AM';
    return label;
  }
}
