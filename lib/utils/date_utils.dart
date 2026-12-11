import 'package:intl/intl.dart';

/// Date formatting helpers for RoomKH.
class AppDateUtils {
  AppDateUtils._();

  static String formatShortDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  static String formatMonthYear(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMMM yyyy').format(date);
  }
}
