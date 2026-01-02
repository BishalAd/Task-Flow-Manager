import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
  static final DateFormat displayDateFormatter = DateFormat('dd MMM yyyy');
  static final DateFormat dateTimeFormatter = DateFormat('dd MMM yyyy HH:mm');
  
  static String formatDate(DateTime date) {
    return dateFormatter.format(date);
  }
  
  static String formatDisplayDate(DateTime date) {
    return displayDateFormatter.format(date);
  }
  
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}